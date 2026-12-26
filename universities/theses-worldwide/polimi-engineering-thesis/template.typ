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
  let en=g("document_language",d:"it")=="en"
  let tr(i,e)=if en{e}else{i}
  let blue=rgb("#728fa5")
  let sc=g("school",d:"Scuola di Ingegneria Industriale e dell’Informazione")
  let lead=if phd{1.95pt}else{2.4pt}
  let pitch=12pt+lead
  set document(title:meta.title,author:names)
  set page(paper:"a4",margin:if phd{(inside:44mm,outside:40mm,top:47mm,bottom:42mm)}else{25mm},numbering:none,header:none,footer:none)
  set text(font:latin-serif,size:12pt,lang:if en{"en"}else{"it"},top-edge:1em,bottom-edge:0pt,fill:black)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  let cl(c,sz:12pt,weight:"regular")=block(width:100%,align(center,text(size:sz,weight:weight,c)))
  let logo=s("cover-logo")
  let mark()=if named and has(logo){
    show figure:set figure(outlined:false,numbering:none)
    show figure: f=>f.body
    logo
  }
  let field(label,value)=if has(value){[ #label: #value ];linebreak()}
  if phd{
    align(center,mark())
    cl([POLITECNICO DI MILANO])
    if has(g("department")){cl(g("department"))}
    cl(tr([DOTTORATO DI RICERCA IN],[DOCTORAL PROGRAMME IN]))
    if has(g("programme")){cl(g("programme"))}
    line(length:100%,stroke:.45pt)
    v(1fr)
    cl(meta.title,sz:17pt)
    if has(g("subtitle")){cl(g("subtitle"))}
    v(.65fr)
    if named{
      align(right,{
        text(size:10pt,tr([Tesi di dottorato di:],[Doctoral dissertation of:]))
        linebreak()
        strong(author)
      })
      v(12pt)
      for (label,value) in ((tr("Relatore","Supervisor"),g("supervisor")),(tr("Tutor","Tutor"),g("tutor")),(tr("Correlatore","Co-supervisor"),g("co_supervisor")),(tr("Coordinatore","Chair of the doctoral programme"),g("coordinator"))){
        if has(value){
          text(size:10pt,[#label:])
          linebreak()
          strong(value)
          v(8pt)
        }
      }
    }
    v(.6fr)
    cl([#g("academic_year") #if has(g("cycle")){[ – #g("cycle")]}])
    v(10pt)
  }else{
    mark()
    text(size:18pt,weight:"bold",font:latin-sans)[POLITECNICO DI MILANO]
    linebreak()
    text(size:12pt,fill:blue,sc)
    v(.65fr)
    block(width:100%,text(size:28pt,fill:blue,meta.title))
    if has(g("subtitle")){text(size:16pt,fill:blue,g("subtitle"))}
    v(14pt)
    text(fill:blue,if bachelor{tr([ELABORATO DI LAUREA IN],[BACHELOR PROJECT REPORT IN])}else{[TESI DI LAUREA MAGISTRALE IN]})
    if has(g("programme")){linebreak();text(size:12pt,fill:blue,g("programme"))}
    v(18pt)
    if named and has(author){text(size:16pt,[#tr("Autore","Author"): #strong(author)])}
    v(1fr)
    if named{
      field(tr("Matricola","Student ID"),g("student_id"))
      field(if bachelor{tr("Tutor accademico","Academic tutor")}else{tr("Relatore","Advisor")},g("supervisor"))
      if bachelor{field(tr("Tutor aziendale","Industry tutor"),g("tutor"))}
      field(tr("Correlatore","Co-advisor"),g("co_supervisor"))
    }
    field(tr("Anno Accademico","Academic Year"),g("academic_year"))
  }
  pagebreak(weak:true)
  if not bachelor{
    box(height:1pt)
    pagebreak()
  }
  let app=state("polimi-app",false)
  let front=state("polimi-front",true)
  let chapterbreak()={
    pagebreak(weak:true)
    if not bachelor{
      metadata("polimi-blank")
      pagebreak(to:"odd",weak:true)
    }
  }
  let blank()={
    let p=here().page()
    query(metadata.where(value:"polimi-blank")).any(m=>m.location().page()==p) and not query(heading.where(level:1)).any(h=>h.location().page()==p) and not query(metadata.where(value:"polimi-body")).any(m=>m.location().page()==p)
  }
  let fmt()=if front.get() and not bachelor{if phd{"I"}else{"i"}}else{"1"}
  let header()=context {
    if not blank(){
      let p=here().page()
      let hs=query(heading.where(level:1).before(here()))
      let current=query(heading.where(level:1)).filter(h=>h.location().page()==p)
      let h=if current.len()>0{current.first()}else if hs.len()>0{hs.last()}else{none}
      let starts=query(metadata.where(value:"polimi-body"))
      let first=if starts.len()>0{starts.first().location().page()}else{999999}
      let num=if bachelor{str(p)}else if p < first{numbering(if phd{"I"}else{"i"},p - 2)}else{str(p - first + 1)}
      set text(size:if phd{10pt}else{12pt})
      if phd {
        if current.len()==0 and h!=none and not front.get(){
          let secs=query(heading.where(level:2).before(here()))
          let sub=if secs.len()>0 and secs.last().location().page()>=h.location().page(){secs.last().body}else{h.body}
          let label=if calc.odd(p){sub}else{h.body}
          align(if calc.odd(p){right}else{left},text(font:latin-sans,weight:"bold",label))
          line(length:100%,stroke:.4pt)
        }
      }else if bachelor{
        align(right,num)
      }else{
        let label=if h==none{[]}else if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) | #h.body]}
        if current.len()>0{
          align(right,num)
        }else if calc.odd(p){
          grid(columns:(1fr,auto),align:(left,right),label,num)
        }else{
          grid(columns:(auto,1fr),align:(left,right),num,label)
        }
      }
    }
  }
  set page(margin:if phd{(inside:44mm,outside:40mm,top:47mm,bottom:42mm)}else{(x:25mm,top:30mm,bottom:25mm)},numbering:if bachelor{"1"}else if phd{"I"}else{"i"},header:header(),footer:context if phd and not blank(){align(center,text(size:10pt,counter(page).display(fmt())))},footer-descent:1em)
  if not bachelor{counter(page).update(1)}
  set par(justify:true,leading:lead,spacing:if phd{lead}else{lead+10pt},first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(font:if phd{latin-sans}else{latin-serif},fill:if phd or bachelor{black}else{blue},weight:if phd or bachelor{"bold"}else{"regular"},size:if phd{17.22pt}else if bachelor{16pt}else{24pt})
  show heading:set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  show heading:set block(sticky:true,above:0pt,below:if phd{0pt}else{22pt})
  show heading.where(level:2):set text(size:if phd{14.35pt}else if bachelor{14pt}else{18pt})
  show heading.where(level:3):set text(size:if phd{12pt}else if bachelor{12pt}else{14pt})
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:if phd{10pt}else{12pt})
  show heading.where(level:2):set block(above:pitch,below:if phd{1pt}else{12pt})
  show heading.where(level:3):set block(above:pitch,below:12pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(above:lead,below:lead)
  show heading.where(level:2): h=>{
    if phd{block(width:100%,{h;line(length:100%,stroke:.4pt)})}
    else{h}
  }
  let title(t,c,listed:true,pre:true,owned-heading:false)={
    let slot-nodes=if owned-heading{if c.has("children"){c.children}else{(c,)}}else{()}
    let owned-root=if owned-heading{slot-nodes.position(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))}
    let remaining-slot=if owned-root==none{c}else{(slot-nodes.slice(0,owned-root)+slot-nodes.slice(owned-root+1)).join()}

    if phd{
      if pre{v(20mm)}
      line(length:100%,stroke:.5pt)
      v(10mm)
      align(right,if owned-root==none{heading(numbering:none,outlined:listed,t)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}})
      v(7mm)
      line(length:100%,stroke:.5pt)
      v(25mm)
    }else{
      if not bachelor{v(15mm)}
      if owned-root==none{heading(numbering:none,outlined:listed,t)}else{{set heading(numbering:none,outlined:listed);slot-nodes.at(owned-root)}}
    }
    remaining-slot
  }
  let abs(k,t,keywords,label)={
    if has(s(k)){
      chapterbreak()
      title(t,{
        s(k)
        if keywords.len()>0{parbreak();[*#label:* #keywords.join(", ")]}
      })
    }
  }
  if bachelor{
    if has(s("abstract")){title([Executive Summary],s("abstract"),listed:false);chapterbreak()}
  }else{
    abs("abstract-en",[Abstract],meta.keywords_en_list,"Keywords")
    abs("abstract",if phd{tr([Riassunto],[Summary])}else{[Abstract in italiano]},meta.keywords_list,"Parole chiave")
    context if query(heading.where(outlined:true)).len()>0{
      chapterbreak()
      title(tr([Indice],[Contents]),outline(title:none,depth:4),listed:false)
    }
  }
  chapterbreak()
  front.update(false)
  set page(numbering:"1")
  if not bachelor{counter(page).update(1)}
  metadata("polimi-body")
  let prefix()={
    let n=calc.max(1,counter(heading).get().at(0,default:1))
    if app.get(){numbering("A",n)}else{n}
  }
  set heading(numbering:"1.1.")
  show heading.where(level:1): h=>{
    if h.numbering!=none{
      chapterbreak()
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      if phd{
        v(7mm)
        line(length:100%,stroke:.5pt)
        v(45mm)
        align(right,h)
        v(7mm)
        line(length:100%,stroke:.5pt)
        v(12mm)
      }else{
        if not bachelor{v(16mm)}
        h
      }
    }else{h}
  }
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:tr([Figura],[Figure]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure(supplement:tr([Tabella],[Table]),numbering:n=>[#prefix().#n])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(size:if phd{10pt}else{11pt})
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show figure.caption:set block(width:100%)
  show figure.caption:set align(if phd{left}else{center})
  set math.equation(numbering:n=>[(#prefix().#n)],supplement:tr([Equazione],[Equation]),number-align:right)
  set table(align:left+top)
  show table.cell:set text(size:if phd{9pt}else{11pt})
  show table.cell:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show footnote.entry:set text(size:if phd{8pt}else{10pt})
  show footnote.entry:set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  if has(s("introduction")){title(tr([Introduzione],[Introduction]),s("introduction"),owned-heading:true)}
  s("body")
  if has(s("conclusion")){chapterbreak();title(tr([Conclusioni],[Conclusion]),s("conclusion"))}
  if has(s("bibliography")){chapterbreak();title(tr([Bibliografia],[Bibliography]),render-bib(s("bibliography"),size:12pt,leading:lead))}
  if has(s("appendix")){
    chapterbreak()
    app.update(true)
    counter(heading).update(0)
    set heading(numbering:"A.1.")
    let a=s("appendix")
    let ns=if a.has("children"){a.children}else{(a,)}
    if not ns.any(x=>x.func()==heading and x.fields().at("depth",default:x.fields().at("level",default:1))==1){heading(level:1,tr([Appendice],[Appendix]))}
    a
  }
  if not bachelor{
    context if query(figure.where(kind:image,outlined:true)).len()>0{chapterbreak();title(tr([Indice delle figure],[List of figures]),outline(title:none,target:figure.where(kind:image)))}
    context if query(figure.where(kind:table,outlined:true)).len()>0{chapterbreak();title(tr([Indice delle tabelle],[List of tables]),outline(title:none,target:figure.where(kind:table)))}
  }
  if has(s("symbols")){chapterbreak();title(tr([Elenco dei simboli],[List of symbols]),s("symbols"))}
  if named and has(s("acknowledgements")){
    chapterbreak()
    heading(numbering:none,tr([Ringraziamenti],[Acknowledgments]))
    s("acknowledgements")
  }
}
