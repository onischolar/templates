#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let p(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let named=not meta.is_blind
  let name=if named and meta.authors.len()>0{meta.authors.first().name}else{""}
  let kind=p("degree",default:"master")
  let degrees=(bachelor:("Bakalárska práca","Bachelor thesis","bakalár","Bachelor"),master:("Diplomová práca","Master thesis","magister","Master"),doctor:("Dizertačná práca","Doctoral dissertation","doktor","Doctor"),rigor:("Rigorózna práca","Rigorosum thesis","rigorózna","Rigorosum")).at(kind,default:("Diplomová práca","Master thesis","magister","Master"))
  let faculty=p("faculty")
  let school="PREŠOVSKÁ UNIVERZITA V PREŠOVE"
  let city=p("city",default:"Prešov")
  let year=p("year")
  let lead=8.7pt
  set document(title:meta.title,author:if name!=""{(name,)}else{()})
  set text(font:latin-serif,lang:"sk",size:12pt,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:(left:35mm,right:20mm,top:25mm,bottom:25mm),numbering:none)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  let center-line(c,size:12pt,weight:"regular")=block(width:100%,align(center,text(size:size,weight:weight,c)))
  let header()={
    center-line(school,weight:"bold")
    if has(faculty){center-line(upper(faculty),weight:"bold")}
  }
  let title-block(size)={
    center-line(upper(meta.title),size:size,weight:"bold")
    if has(p("subtitle")){center-line(upper(p("subtitle")),size:size,weight:"bold")}
    v(14pt)
    center-line(degrees.first(),size:14pt,weight:"bold")
  }
  let footer-cover(inner:false)={
    if has(year){center-line(if inner{city+" "+year}else{year},weight:"bold")}
    if has(name){center-line(name,weight:"bold")}
  }
  // The cover is not part of the folio sequence; title leaf is counted as page 1.
  header()
  v(170pt)
  title-block(16pt)
  v(1fr)
  footer-cover()
  v(13pt)
  pagebreak()
  counter(page).update(1)
  header()
  v(161pt)
  title-block(14pt)
  v(65pt)
  let info=(("Študijný program:",p("program")),("Študijný odbor:",p("field")),("Školiace pracovisko:",p("department")),("Školiteľ:",if named{p("supervisor")}else{""}),("Konzultant:",if named{p("consultant")}else{""})).filter(x=>has(x.last()))
  if info.len()>0{
    grid(columns:(40mm,1fr),align:left+top,column-gutter:0pt,row-gutter:lead,..info.map(x=>(x.first(),x.last())).flatten())
  }
  v(1fr)
  footer-cover(inner:true)
  v(13pt)
  pagebreak()
  set page(numbering:"1",number-align:center+bottom)
  counter(page).update(2)
  set par(first-line-indent:(amount:7.5mm,all:true),leading:lead,spacing:lead+6pt,justify:true)
  set heading(numbering:"1.1.1",supplement:[Kapitola])
  show heading:set text(size:14pt,weight:"bold")
  show heading:set align(left)
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(sticky:true,above:21pt,below:16pt)
  show heading.where(level:1):set block(above:0pt,below:22pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set block(below:14.5pt)
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:12pt)
  show heading.where(level:1,numbering:"1.1.1"):h=>{
    pagebreak(weak:true)
    upper(h)
  }
  let section(t,content,listed:true,owned-heading:false)={
    pagebreak(weak:true)
    let slot-nodes=if content.has("children"){content.children}else{(content,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(numbering:none,outlined:listed,t)
      content
    }
  }
  if has(s("assignment")) {section([ZADANIE ZÁVEREČNEJ PRÁCE],s("assignment"),listed:false)}
  if named{
    pagebreak(weak:true)
    v(280pt)
    center-line([Čestné vyhlásenie],size:14pt,weight:"bold")
    v(14pt)
    if has(s("declaration")){s("declaration")}
    else{
      let form=if kind=="rigor"{"rigoróznu prácu"}else{"záverečnú prácu"}
      [Čestne vyhlasujem, že som #form vypracoval(a) samostatne na základe svojich vedomostí s využitím informačných zdrojov uvedených v zozname bibliografických odkazov.]
      parbreak()
      if p("ai_use")=="no"{[Vyhlasujem, že nástroje umelej inteligencie som nepoužil(a).]}
      else if p("ai_use")=="yes"{[Vyhlasujem, že nástroje umelej inteligencie som použil(a) v súlade s príslušnými právnymi predpismi, akademickými právami a slobodami, etickými a morálnymi zásadami za súčasného dodržania akademickej integrity a že ich použitie je v práci vhodným spôsobom označené.]}
    }
    if has(p("ai_disclosure")){parbreak();p("ai_disclosure")}
    v(52pt)
    block(width:100%,grid(columns:(1fr,1fr),align:(left,bottom+right),[ #city #p("submission_date")],align(center,line(length:63mm,stroke:.5pt))))
    pagebreak(weak:true)
  }
  if named and has(s("acknowledgements")){section([POĎAKOVANIE],s("acknowledgements"),listed:false)}
  let abstract(english:false)={
    let ttl=if english{p("title_en")}else{meta.title}
    let fac=if english{p("faculty_en",default:faculty)}else{faculty}
    let dep=if english{p("department_en",default:p("department"))}else{p("department")}
    let a=p("author_sort",default:name)
    let kw=if english{meta.keywords_en_list}else{meta.keywords_list}
    section(if english{[ABSTRACT]}else{[ABSTRAKT]},{
      set text(lang:if english{"en"}else{"sk"})
      {
        set par(first-line-indent:0pt,justify:true)
        context{
          if named and has(a){[#a. ]}
          if has(ttl){emph(ttl);[ ]}
          [\[#if english{degrees.at(1)}else{lower(degrees.first())}\]. ]
          if english{[University of Prešov (Prešov, Slovakia). ]}else{[Prešovská univerzita v Prešove (Prešov, Slovensko). ]}
          if has(fac){[#fac. ]}
          if has(dep){[#dep. ]}
          if named and has(p("supervisor")){[#if english{[Supervisor:]}else{[Školiteľ:]} #p("supervisor"). ]}
          [#if english{[Degree of qualification: #degrees.last().]}else{[Stupeň odbornej kvalifikácie: #degrees.at(2).]} ]
          if has(year){[#city: #if has(p("faculty_abbr")){[#p("faculty_abbr"), ]}#year. ]}
          [#counter(page).final().first() #if english{[p.]}else{[s.]}]
        }
      }
      v(lead)
      s(if english{"abstract-en"}else{"abstract"})
      if kw.len()>0{
        v(lead)
        block({
          set par(first-line-indent:0pt)
          strong(if english{[Key words:]}else{[Kľúčové slová:]})
          linebreak()
          kw.join(". ")+"."
        })
      }
      if has(p("udc")){v(lead);block([#strong(if english{[UDC:]}else{[MDT:]}) #p("udc")])}
    },listed:false)
  }
  if has(s("abstract")){abstract()}
  if has(s("abstract-en")){abstract(english:true)}
  show figure.where(kind:image):set figure(supplement:[Obrázok],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Tabuľka],numbering:"1")
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.4em))
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption.where(position:bottom):set align(center)
  show figure.caption.where(position:top):set align(left)
  show figure:set block(above:lead,below:lead)
  set table(align:left+top,stroke:.5pt)
  show table:set text(size:10pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[Rovnica])
  context{
    let targets=heading.where(outlined:true)
    if query(targets).len()>0{
      section([OBSAH],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        show outline.entry.where(level:1): e => {show text:upper; e}
        outline(title:none,target:targets,depth:3,indent:1.2em)
      },listed:false)
    }
  }
  context{
    let im=selector(figure.where(kind:image)).before(<presov-appendix-start>)
    let tb=selector(figure.where(kind:table)).before(<presov-appendix-start>)
    if query(im).len()>0 or query(tb).len()>0{
      section([ZOZNAM ILUSTRÁCIÍ A TABULIEK],{
        set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
        if query(im).len()>0{block([ZOZNAM OBRÁZKOV]);outline(title:none,target:im)}
        if query(tb).len()>0{v(lead);block([ZOZNAM TABULIEK]);outline(title:none,target:tb)}
      })
    }
  }
  if has(s("abbreviations")){section([ZOZNAM SKRATIEK A ZNAČIEK],s("abbreviations"))}
  if has(s("glossary")){section([SLOVNÍK],s("glossary"))}
  if has(s("introduction")){section([ÚVOD],s("introduction"),owned-heading:true)}
  pagebreak(weak:true)
  counter(heading).update(0)
  s("body")
  if has(s("conclusion")){section([ZÁVER],s("conclusion"))}
  if has(s("resume")){section([RESUMÉ],s("resume"))}
  if has(s("bibliography")) or has(s("bib_manual")){
    section([ZOZNAM BIBLIOGRAFICKÝCH ODKAZOV],{
      set par(justify:false)
      set text(size:12pt)
      let manual=slots.at("bib_manual",default:none)
      if manual!=none {manual}
      oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:lead,entry-spacing:lead,hanging-indent:5mm)
    })
  }
  [#metadata(none) <presov-appendix-start>]
  if has(s("appendix")){
    pagebreak(weak:true)
    heading(numbering:none)[PRÍLOHY]
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Príloha],outlined:false)
    show heading.where(level:1): h => [Príloha #counter(heading).display(h.numbering) #h.body]
    show heading.where(level:1):set text(size:12pt,weight:"regular")
    let a=s("appendix")
    let children=if a.has("children"){a.children}else{(a,)}
    if not children.any(c=>c.func()==heading and c.fields().at("depth",default:c.fields().at("level",default:1))==1){heading(level:1)[Doplňujúci materiál]}
    a
  }
}
