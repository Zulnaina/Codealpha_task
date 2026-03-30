<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<title>Lingua — Language Learning</title>

<link href="https://fonts.googleapis.com/css2?family=Fraunces:wght@300;700;900&family=DM+Sans:wght@300;400;500;600&display=swap" rel="stylesheet">

<style>

:root{
--bg:#0d0f14;
--surface:#161921;
--surface2:#1e222d;
--border:#2a2f3d;
--accent:#e8c547;
--accent2:#f0845c;
--accent3:#7eb8f7;
--text:#eef0f5;
--muted:#6b7280;
--success:#5dca8a;
--danger:#f07070;
--radius:16px;
}

*{
margin:0;
padding:0;
box-sizing:border-box;
}

body{
font-family:'DM Sans',sans-serif;
background:var(--bg);
color:var(--text);
min-height:100vh;
overflow-x:hidden;
}

/* splash */
#splash{
position:fixed;
inset:0;
display:flex;
flex-direction:column;
align-items:center;
justify-content:center;
gap:20px;
background:var(--bg);
z-index:5;
}

#splash h1{
font-family:'Fraunces',serif;
font-size:4rem;
color:var(--accent);
}

.lang-grid{
display:flex;
gap:10px;
flex-wrap:wrap;
justify-content:center;
max-width:400px;
}

.lang-btn{
padding:10px 16px;
border-radius:50px;
border:1px solid var(--border);
background:var(--surface);
color:var(--text);
cursor:pointer;
}

.lang-btn.sel{
background:var(--accent);
color:#000;
}

.splash-cta{
padding:12px 28px;
border:none;
border-radius:50px;
background:var(--accent);
color:#000;
cursor:pointer;
display:none;
}

.splash-cta.visible{
display:block;
}

/* layout */
#app{
display:none;
}

.sidebar{
position:fixed;
left:0;
top:0;
bottom:0;
width:220px;
background:var(--surface);
padding:25px;
}

.nav-item{
padding:10px;
cursor:pointer;
color:var(--muted);
}

.nav-item.active{
color:var(--accent);
}

.main{
margin-left:220px;
padding:30px;
}

/* cards */
.card-scene{
max-width:400px;
height:250px;
perspective:1000px;
cursor:pointer;
margin-top:30px;
}

.card-inner{
width:100%;
height:100%;
position:relative;
transition:transform .5s;
transform-style:preserve-3d;
}

.card-inner.flipped{
transform:rotateY(180deg);
}

.card-face{
position:absolute;
inset:0;
border-radius:20px;
background:var(--surface);
display:flex;
flex-direction:column;
align-items:center;
justify-content:center;
backface-visibility:hidden;
}

.card-face.back{
transform:rotateY(180deg);
background:var(--surface2);
}

.fc-btn{
padding:10px 20px;
margin-top:10px;
border-radius:50px;
border:1px solid var(--border);
background:none;
color:white;
cursor:pointer;
}

.quiz-opt{
padding:12px;
margin:6px 0;
width:100%;
border-radius:10px;
border:1px solid var(--border);
background:var(--surface);
cursor:pointer;
}

.vocab-item{
background:var(--surface);
padding:12px;
margin:8px 0;
border-radius:10px;
display:flex;
justify-content:space-between;
}

.view{
display:none;
}

.view.active{
display:block;
}

</style>
</head>

<body>

<div id="splash">

<h1>Lingua</h1>

<p>Select language</p>

<div id="langGrid" class="lang-grid"></div>

<button id="startBtn" class="splash-cta" onclick="startApp()">Start</button>

</div>


<div id="app">

<div class="sidebar">

<div class="nav-item active" onclick="showView('dashboard')" id="nav-dashboard">Dashboard</div>

<div class="nav-item" onclick="showView('flashcards')" id="nav-flashcards">Flashcards</div>

<div class="nav-item" onclick="showView('quiz')" id="nav-quiz">Quiz</div>

<div class="nav-item" onclick="showView('vocab')" id="nav-vocab">Vocabulary</div>

</div>


<div class="main">

<div id="view-dashboard" class="view active">

<h2>Dashboard</h2>

<p id="stats"></p>

</div>


<div id="view-flashcards" class="view">

<h2>Flashcards</h2>

<div class="card-scene" onclick="flipCard()">

<div id="cardInner" class="card-inner">

<div class="card-face">

<h1 id="cardWord"></h1>

</div>

<div class="card-face back">

<h2 id="cardTrans"></h2>

</div>

</div>

</div>

<button class="fc-btn" onclick="nextCard()">Next</button>

</div>


<div id="view-quiz" class="view">

<h2>Quiz</h2>

<div id="quizWrap"></div>

</div>


<div id="view-vocab" class="view">

<h2>Vocabulary</h2>

<div id="vocabList"></div>

</div>

</div>

</div>


<script>

/* DATA */

const LANGUAGES=[
{code:"es",name:"Spanish"},
{code:"fr",name:"French"},
{code:"de",name:"German"}
];

const VOCAB={

es:[
{word:"Hola",trans:"Hello"},
{word:"Gracias",trans:"Thank you"},
{word:"Casa",trans:"House"}
],

fr:[
{word:"Bonjour",trans:"Hello"},
{word:"Merci",trans:"Thank you"},
{word:"Maison",trans:"House"}
],

de:[
{word:"Hallo",trans:"Hello"},
{word:"Danke",trans:"Thank you"},
{word:"Haus",trans:"House"}
]

};


/* STATE */

let state={
lang:null,
index:0,
quizIndex:0,
score:0
};


/* INIT */

const grid=document.getElementById("langGrid");

LANGUAGES.forEach(l=>{

let b=document.createElement("button");

b.className="lang-btn";

b.textContent=l.name;

b.onclick=()=>{

document.querySelectorAll(".lang-btn").forEach(x=>x.classList.remove("sel"));

b.classList.add("sel");

state.lang=l.code;

document.getElementById("startBtn").classList.add("visible");

};

grid.appendChild(b);

});


function startApp(){

if(!state.lang)return;

document.getElementById("splash").style.display="none";

document.getElementById("app").style.display="block";

renderDashboard();

renderCard();

}


/* NAV */

function showView(v){

document.querySelectorAll(".view").forEach(x=>x.classList.remove("active"));

document.getElementById("view-"+v).classList.add("active");

document.querySelectorAll(".nav-item").forEach(x=>x.classList.remove("active"));

document.getElementById("nav-"+v).classList.add("active");

if(v=="quiz")startQuiz();

if(v=="vocab")renderVocab();

}


/* DASHBOARD */

function renderDashboard(){

document.getElementById("stats").innerText=

"Words: "+state.index+

" | Quiz Score: "+state.score;

}


/* FLASHCARDS */

function renderCard(){

let deck=VOCAB[state.lang];

let card=deck[state.index%deck.length];

document.getElementById("cardWord").innerText=card.word;

document.getElementById("cardTrans").innerText=card.trans;

document.getElementById("cardInner").classList.remove("flipped");

}


function flipCard(){

document.getElementById("cardInner").classList.toggle("flipped");

}


function nextCard(){

state.index++;

renderDashboard();

renderCard();

}


/* QUIZ */

function startQuiz(){

state.quizIndex=0;

state.score=0;

renderQuestion();

}


function renderQuestion(){

let deck=VOCAB[state.lang];

if(state.quizIndex>=deck.length){

document.getElementById("quizWrap").innerHTML=

"<h2>Score "+state.score+"/"+deck.length+"</h2>";

return;

}

let q=deck[state.quizIndex];

let options=[...deck].sort(()=>Math.random()-.5);

document.getElementById("quizWrap").innerHTML=

"<h3>"+q.word+"</h3>"+

options.map(o=>

"<button class='quiz-opt' onclick='answer(\""+o.trans+"\")'>"+o.trans+"</button>"

).join("");

}


function answer(ans){

let correct=VOCAB[state.lang][state.quizIndex].trans;

if(ans==correct)state.score++;

state.quizIndex++;

renderQuestion();

}


/* VOCAB */

function renderVocab(){

let deck=VOCAB[state.lang];

let html="";

deck.forEach(w=>{

html+="<div class='vocab-item'><b>"+w.word+"</b>"+w.trans+"</div>";

});

document.getElementById("vocabList").innerHTML=html;

}

</script>

</body>

</html>