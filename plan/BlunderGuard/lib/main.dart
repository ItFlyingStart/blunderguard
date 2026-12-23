import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:chess/chess.dart' as chess;
import 'package:shared_preferences/shared_preferences.dart';
import 'training.dart';

const gold = Color(0xffe6b64e), bg = Color(0xff091522), panel = Color(0xff142638);
const light = Color(0xffead5b1), dark = Color(0xff926744);
void main() => runApp(const BlunderGuard());
class BlunderGuard extends StatelessWidget {
 const BlunderGuard({super.key});
 @override Widget build(BuildContext context) => MaterialApp(title:'BlunderGuard', debugShowCheckedModeBanner:false,
 theme:ThemeData(useMaterial3:true,brightness:Brightness.dark,scaffoldBackgroundColor:bg,
 colorScheme:const ColorScheme.dark(primary:gold,secondary:Color(0xff43c6ad),surface:panel)),home:const Shell());
}
class Shell extends StatefulWidget {
 const Shell({super.key});
 @override State<Shell> createState()=>_ShellState();
}
class _ShellState extends State<Shell> {
 int tab=0; bool ready=false; Map<String,Review> reviews={};
 @override void initState(){super.initState();load();}
 Future<void> load() async {final p=await SharedPreferences.getInstance();if(mounted)setState((){reviews=decodeReviews(p.getString('reviews'));ready=true;});}
 Future<void> record(Puzzle p,bool correct) async {
  if(!mounted)return;
  setState((){reviews[p.id]=schedule(reviews[p.id],correct,DateTime.now());});
  final prefs=await SharedPreferences.getInstance();
  await prefs.setString('reviews',jsonEncode(reviews.map((k,v)=>MapEntry(k,v.toJson()))));
 }
 bool due(Puzzle p)=>reviews[p.id]==null||reviews[p.id]!.dueMillis<=DateTime.now().millisecondsSinceEpoch;
 void open(Puzzle p){Navigator.of(context).push(MaterialPageRoute(builder:(_)=>Trainer(puzzle:p,onResult:record)));}
 @override Widget build(BuildContext context){
  if(!ready)return const Scaffold(body:Center(child:CircularProgressIndicator()));
  final queue=puzzles.where(due).toList();
  return Scaffold(appBar:AppBar(title:Text(['BlunderGuard','Training','Memory','Progress'][tab])),
  body:SafeArea(child:ListView(padding:const EdgeInsets.all(16),children:[
   if(tab==0)...[
    const Text('LEARN • REMEMBER • WIN',style:TextStyle(color:gold,letterSpacing:2)),
    const SizedBox(height:24),const Text('Your daily practice',style:TextStyle(fontSize:28,fontWeight:FontWeight.bold)),
    Text('${queue.length} exercises ready for review'),const SizedBox(height:16),
    FilledButton.icon(onPressed:()=>open(queue.isEmpty?puzzles.first:queue.first),icon:const Icon(Icons.play_arrow),label:const Text('Start training')),
    const SizedBox(height:20),const Card(child:ListTile(leading:Icon(Icons.lightbulb_outline,color:gold),title:Text('C.A.R.E. checklist'),subtitle:Text('Checks • Attacks • Replies • Evaluate'))),
   ],
   if(tab==1)...[const Text('Endgame practice',style:TextStyle(fontSize:24)),
    for(final p in puzzles)Card(child:ListTile(leading:const Icon(Icons.emoji_events_outlined,color:gold),title:Text(p.title),subtitle:const Text('Mate in one'),onTap:()=>open(p))),
    const Card(child:ListTile(title:Text('Middlegame tactics'),subtitle:Text('Planned: forks, pins and hanging pieces')))],
   if(tab==2)...[const Text('Memory review',style:TextStyle(fontSize:24)),const Text('Recall the move before asking for a hint.'),
    for(final p in puzzles)Card(child:ListTile(title:Text(p.title),subtitle:Text(reviews[p.id]==null?'New': 'Next review: ${DateTime.fromMillisecondsSinceEpoch(reviews[p.id]!.dueMillis).toLocal().toString().split(' ').first}'),onTap:()=>open(p)))],
   if(tab==3)...[const Text('Your progress',style:TextStyle(fontSize:24)),
    Card(child:ListTile(title:Text('${reviews.values.where((r)=>r.successes>=3).length} / ${puzzles.length} patterns mastered'),subtitle:const Text('Mastery: three consecutive correct reviews'))),
    Card(child:ListTile(title:Text('${reviews.length} exercises attempted')))]
  ])),bottomNavigationBar:NavigationBar(selectedIndex:tab,onDestinationSelected:(i)=>setState(()=>tab=i),destinations:const[
   NavigationDestination(icon:Icon(Icons.home_outlined),label:'Home'),NavigationDestination(icon:Icon(Icons.school_outlined),label:'Train'),NavigationDestination(icon:Icon(Icons.psychology_outlined),label:'Memory'),NavigationDestination(icon:Icon(Icons.bar_chart),label:'Progress')]));
 }
}
class Trainer extends StatefulWidget {
 final Puzzle puzzle; final Future<void> Function(Puzzle,bool) onResult;
 const Trainer({super.key,required this.puzzle,required this.onResult});
 @override State<Trainer> createState()=>_TrainerState();
}
class _TrainerState extends State<Trainer> {
 late chess.Chess game; String? selected; String message='White to move. Find checkmate in one.';
 bool hint=false,finished=false,assisted=false;
 @override void initState(){super.initState();game=chess.Chess.fromFEN(widget.puzzle.fen);}
 static const pieces={'K':'♔','Q':'♕','R':'♖','B':'♗','N':'♘','P':'♙','k':'♚','q':'♛','r':'♜','b':'♝','n':'♞','p':'♟︎'};
 Map<String,String> readBoard(String fen){final out=<String,String>{};final rows=fen.split(' ').first.split('/');
  for(var r=0;r<8;r++){var f=0;for(final c in rows[r].split('')){final n=int.tryParse(c);if(n!=null){f+=n;}else{out['${'abcdefgh'[f]}${8-r}']=c;f++;}}}return out;}
 Future<void> tap(String square) async {
  if(finished)return;final board=readBoard(game.fen),piece=board[square];
  if(piece!=null&&piece==piece.toUpperCase()){setState((){selected=square;message='Choose a destination.';});return;}
  if(selected==null)return;final move='$selected$square';final trial=chess.Chess.fromFEN(widget.puzzle.fen);
  final result=trial.move({'from':selected,'to':square,'promotion':'q'});
  if(result==null||result==false){setState((){message='Illegal move. Try another square.';});return;}
  final correct=move==widget.puzzle.answer;
  setState((){if(correct){game=trial;finished=true;selected=null;message='Correct! ${widget.puzzle.explanation}';}else{message='Not the target move. Try again.';selected=null;assisted=true;}});
  if(correct)await widget.onResult(widget.puzzle,!assisted);
 }
 @override Widget build(BuildContext context){final board=readBoard(game.fen);
 return Scaffold(appBar:AppBar(title:Text(widget.puzzle.title)),body:SafeArea(child:ListView(padding:const EdgeInsets.all(12),children:[
 const Text('ENDGAME • MATE IN ONE',style:TextStyle(color:gold,letterSpacing:1.5)),const SizedBox(height:12),
 AspectRatio(aspectRatio:1,child:GridView.builder(physics:const NeverScrollableScrollPhysics(),itemCount:64,gridDelegate:const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount:8),itemBuilder:(_,i){
 final r=i~/8,f=i%8,sq='${'abcdefgh'[f]}${8-r}',p=board[sq];
 return Semantics(label:'$sq ${p??"empty"}',button:true,child:InkWell(onTap:()=>tap(sq),child:Container(color:selected==sq?gold:((r+f).isEven?light:dark),child:Stack(children:[
 Center(child:FittedBox(fit:BoxFit.scaleDown,child:Text(pieces[p]??'',style:TextStyle(fontSize:36,color:p!=null&&p==p.toUpperCase()?Colors.white:Colors.black,shadows:const[Shadow(color:Colors.black54,blurRadius:2)])))),
 if(r==7)Positioned(right:2,bottom:0,child:Text('abcdefgh'[f],style:const TextStyle(fontSize:10,color:Colors.black))),
 if(f==0)Positioned(left:2,top:0,child:Text('${8-r}',style:const TextStyle(fontSize:10,color:Colors.black))) ]))));})),
 const SizedBox(height:16),Card(child:Padding(padding:const EdgeInsets.all(16),child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[const Text('Coach',style:TextStyle(color:gold,fontWeight:FontWeight.bold)),const SizedBox(height:8),Text(message),if(hint)const Text('Hint: look for a protected queen check.')]))),
 if(!finished)OutlinedButton.icon(onPressed:()=>setState((){hint=true;assisted=true;}),icon:const Icon(Icons.lightbulb_outline),label:const Text('Hint')),
 if(finished)FilledButton(onPressed:()=>Navigator.pop(context),child:const Text('Finish'))])));
 }
}
