#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let names=if named{meta.authors.map(a=>a.name)}else{()}
  let author=names.join(", ")
  let degree=g("degree",d:"magistrale")
  let phd=degree=="dottorato"
  let bachelor=degree=="laurea"
  let materials=degree=="magistrale" and g("body_format",d:"general")=="materials"
  let en=g("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let size=if materials{10pt}else{12pt}
  let lead=if phd{3.85pt}else if materials{2pt}else{2.35pt}
  let pitch=size+lead
  let margin=if phd{(x:35mm,y:40mm)}else if materials{25mm}else{(x:38mm,y:32mm)}
  let body-width=if phd{140mm}else if materials{160mm}else{134mm}
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:25mm,numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:3pt,spacing:3pt,justify:false,first-line-indent:0pt)
  let cl(c,sz:12pt,weight:"regular")=block(width:100%,align(center,text(size:sz,weight:weight,c)))
  let mark()=if named and has(s("cover-logo")){
    show figure:set figure(outlined:false,numbering:none)
    show figure:f=>f.body
    align(center,s("cover-logo"))
  }
  if phd{
    mark()
    cl([Politecnico di Torino])
    cl([Scuola di Dottorato / Doctoral School],sz:11pt)
    v(18pt)
    cl([Doctoral Dissertation],sz:14pt)
    cl([Doctoral Program in #g("programme") #if has(g("cycle")){[(#g("cycle") Cycle)]}])
    v(.65fr)
    cl(meta.title,sz:22pt,weight:"bold")
    if has(g("subtitle")){cl(g("subtitle"),sz:15pt,weight:"bold")}
    v(.35fr)
    if named{
      cl([By])
      cl(author,sz:18pt,weight:"bold")
      v(10pt)
      cl("******")
      v(10pt)
      if has(g("supervisor")) or has(g("co_supervisor")){
        cl([Supervisor(s):],weight:"bold")
        if has(g("supervisor")){cl([#g("supervisor"), Supervisor])}
        if has(g("co_supervisor")){cl([#g("co_supervisor"), Co-Supervisor])}
      }
      v(.6fr)
      if has(g("committee")){
        strong([Doctoral Examination Committee:])
        linebreak()
        for person in g("committee").split("\n"){
          person
          linebreak()
        }
      }
    }
    v(.55fr)
    cl([Politecnico di Torino #if has(g("partners")){[ – #g("partners")]}])
    cl(if has(g("session")){g("session")}else{g("academic_year")})
  }else{
    if not materials{mark()}
    cl([POLITECNICO DI TORINO],sz:if materials{22pt}else{20pt},weight:"bold")
    if has(g("college")){cl(g("college"),sz:14pt)}
    v(8pt)
    cl(if bachelor{tr([Corso di Laurea in],[Bachelor degree course in])}else{tr([Corso di Laurea Magistrale in],[Master of Science Course in])},sz:14pt)
    if has(g("programme")){cl(g("programme"),sz:14pt,weight:"bold")}
    if not materials{
      if has(g("academic_year")){cl([A.a. #g("academic_year")])}
      if has(g("session")){cl([#tr("Sessione di laurea","Graduation session") #g("session")])}
    }
    v(1fr)
    if materials{cl(tr([Tesi di Laurea Magistrale],[Master of Science Thesis]),sz:16pt)}
    if bachelor{cl(tr([Prova finale],[Final project]),sz:16pt)}
    cl(meta.title,sz:if materials{20pt}else{24pt},weight:"bold")
    if has(g("subtitle")){cl(g("subtitle"),sz:16pt)}
    if materials{v(15pt);mark()}
    v(.8fr)
    if named{
      grid(columns:(1fr,1fr),gutter:12pt,align:left+top,
        {
          if has(g("supervisor")){
            strong(if bachelor{tr([Tutor],[Tutor])}else{tr([Relatore/i],[Supervisor(s)])})
            linebreak()
            g("supervisor")
            if materials{v(10pt);line(length:70%,stroke:.5pt)}
          }
          if has(g("co_supervisor")){
            v(8pt)
            strong(if bachelor{tr([Co-tutor],[Co-tutor])}else{tr([Correlatore/i],[Co-supervisor(s)])})
            linebreak()
            g("co_supervisor")
          }
        },
        {
          strong(tr([Candidato/a],[Candidate]))
          linebreak()
          author
          if materials{v(10pt);line(length:70%,stroke:.5pt)}
        })
    }
    v(.7fr)
    if materials{
      cl([#g("session")])
      if has(g("academic_year")){cl([Anno Accademico #g("academic_year")])}
    }
  }
  pagebreak(weak:true)
  let front=state("polito-front",true)
  let app=state("polito-app",false)
  let chapter-break()={
    pagebreak(weak:true)
    if materials{
      metadata("polito-blank")
      pagebreak(to:"odd",weak:true)
    }
  }
  let blank()={
    let p=here().page()
    query(metadata.where(value:"polito-blank")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p) and not query(metadata.where(value:"polito-body")).any(m=>m.location().page()==p)
  }
  let fmt()=if front.get(){"i"}else{"1"}
  let footer()=context {
    if not blank(){
      let p=here().page()
      let ischapter=query(heading.where(level:1)).any(h=>h.location().page()==p and h.numbering!=none)
      if not (phd and not front.get() and ischapter and counter(page).get().first()==1){
        align(if materials{if calc.odd(p){right}else{left}}else{center},text(size:10pt,counter(page).display(fmt())))
      }
    }
  }
  let header()=context {
    if not front.get() and not materials and not blank(){
      let p=here().page()
      let hs=query(heading.where(level:1).before(here()))
      if hs.len()>0 and not query(heading.where(level:1)).any(h=>h.location().page()==p){
        let h=hs.last()
        let secs=query(heading.where(level:2).before(here()))
        let title=if phd and calc.odd(p) and secs.len()>0 and secs.last().location().page()>=h.location().page(){secs.last().body}else{h.body}
        align(center,text(size:10pt,style:"italic",title))
        if not phd{line(length:100%,stroke:.45pt)}
      }
    }
  }
  set page(margin:margin,numbering:"i",footer:footer(),header:header(),footer-descent:1em)
  set text(size:size)
  set par(justify:true,leading:lead,spacing:if materials{lead+6pt}else{lead},first-line-indent:if phd{7mm}else{5mm})
  set heading(numbering:none)
  show heading:set text(size:if phd{26pt}else if materials{14pt}else{24pt},weight:"bold")
  show heading.where(level:2):set text(size:if phd{16pt}else if materials{14pt}else{17.2pt},weight:if materials{"regular"}else{"bold"},style:if materials{"italic"}else{"normal"})
  show heading.where(level:3):set text(size:if materials{12pt}else{14pt},weight:if materials{"regular"}else{"bold"})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:size)
  show heading:set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  show heading:set block(above:0pt,below:if materials{28pt}else{18pt},sticky:true)
  show heading.where(level:2):set block(above:if materials{12pt}else{pitch},below:if materials{lead}else{pitch})
  show heading.where(level:3):set block(above:if materials{12pt}else{lead},below:if materials{lead}else{pitch})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:lead,below:lead)
  let part(t,c,listed:false,owned-heading:false)={
    chapter-break()
    let slot-nodes=if c.has("children"){c.children}else{(c,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      c
    }
  }
  if phd{
    if named{
      v(.5fr)
      if has(s("license")){s("license")}
      else if g("license_notice",d:"none")=="cc"{
        [This dissertation is licensed under the Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International license.]
      }
      v(18pt)
      if has(s("originality")){s("originality")}
      else{[Originality declaration];linebreak();[I declare the dissertation is my original work and respects the rights of third parties, including personal data protection.]}
      v(28pt)
      grid(columns:(1fr,1fr),align:(left,right),author,[Turin, #g("session")])
      v(1fr)
      pagebreak(weak:true)
    }
    if has(s("abstract-en")){part([Summary],s("abstract-en"))}
    if has(s("abstract")){part(if has(s("abstract-en")){tr([Riassunto],[Summary in Italian])}else{[Summary]},s("abstract"))}
    if named and has(s("acknowledgements")){part([Acknowledgment],s("acknowledgements"))}
    if named and has(s("dedication")){part([Dedication],emph(s("dedication")))}
  }else{
    if has(s("abstract")){part(tr([Riassunto],if has(s("abstract-en")){[Abstract in Italian]}else{[Abstract]}),s("abstract"))}
    if has(s("abstract-en")){part([Abstract],s("abstract-en"))}
    if not materials and named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"))}
    if named and has(s("dedication")){part(tr([Dedica],[Dedication]),emph(s("dedication")))}
  }
  context if query(heading.where(outlined:true)).len()>0{part(tr([Indice],[Contents]),outline(title:none,depth:3))}
  if not materials{
    context for (kind,label) in ((image,tr([Elenco delle figure],[List of figures])),(table,tr([Elenco delle tabelle],[List of tables]))){
      let sel=figure.where(kind:kind,outlined:true)
      if query(sel).len()>0{part(label,outline(title:none,target:sel))}
    }
  }
  chapter-break()
  front.update(false)
  set page(numbering:"1")
  counter(page).update(1)
  metadata("polito-body")
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  set heading(numbering:if materials{(..ns)=>{let n=ns.pos();if n.len()==1{numbering("1.",..n)}else{numbering("1.1",..n)}}}else{"1.1"})
  show heading.where(level:1): h=>{
    if h.numbering!=none{
      chapter-break()
      if not phd{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      if phd{v(42mm)}
    }
    h
  }
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:if phd{"1"}else{n=>[#prefix().#n]})
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:if phd{"1"}else{n=>[#prefix().#n]})
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption: c=>context {
    set align(if measure(c.body).width + 60pt > body-width{left}else{center})
    c
  }
  set math.equation(numbering:if phd{"(1)"}else{n=>[(#prefix().#n)]},supplement:tr([Equazione],[Equation]),number-align:right)
  show math.equation.where(block:true):set align(if materials{left}else{center})
  set table(align:left+top)
  show table.cell:set text(size:size)
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  if has(s("introduction")){part(tr([Introduzione],[Introduction]),s("introduction"),listed:true,owned-heading:true)}
  s("body")
  if has(s("conclusion")){part(tr([Conclusioni],[Conclusion]),s("conclusion"),listed:true)}
  if has(s("symbols")){part(tr([Lista dei simboli],[List of symbols]),s("symbols"),listed:true)}
  if has(s("bibliography")){part(tr([Bibliografia],[References]),render-bib(s("bibliography"),size:size,leading:lead),listed:true)}
  if has(s("appendix")){
    chapter-break()
    app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1", supplement: tr([Appendice],[Appendix]))
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Appendice],[Appendix]))}
    a
  }
  if materials and named and has(s("acknowledgements")){part(tr([Ringraziamenti],[Acknowledgments]),s("acknowledgements"),listed:true)}

  if (not phd) and not meta.is_blind and ("license", "originality",).any(k=>slots.at(k,default:none) not in (none,"",[],[ ],())) {
    block(width:100%,above:5pt,below:3pt,inset:5pt,stroke:.5pt,text(if meta.lang_code == "it" { "La pagina di licenza e dichiarazione di originalità appartiene alla tesi di dottorato. Selezionare Dottorato per verificarla." } else { "The license and originality declaration page belongs to the doctoral thesis format. Choose Doctorate to review it." }))
  }
}
