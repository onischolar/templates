#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ])
  let en=meta.at("lang_code",default:"pl")=="en"
  let tr(pl,english)=if en{english}else{pl}
  let nm=if not meta.is_blind and meta.authors.len()>0{meta.authors.first().name}else{""}
  let dash(x)=if has(x){x}else{[–]}
  let degree=p("degree",default:"bachelor")
  let degree-name=if degree=="master"{tr("Praca magisterska","Master’s thesis")}else if degree=="engineer"{tr("Praca inżynierska","Engineering thesis")}else{tr("Praca licencjacka","Bachelor’s thesis")}
  let school=tr("UNIWERSYTET SZCZECIŃSKI","UNIVERSITY OF SZCZECIN")
  let faculty=tr("WYDZIAŁ EKONOMII, FINANSÓW I ZARZĄDZANIA","FACULTY OF ECONOMICS, FINANCE AND MANAGEMENT")
  let lead=6pt
  let linebox(body,size:12pt,weight:"regular",where:center,font:latin-serif)=block(width:100%,{
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    align(where,text(font:font,size:size,weight:weight,body))
  })
  set document(title:meta.title,author:if has(nm){(nm,)}else{()})
  set text(font:latin-serif,lang:tr("pl","en"),size:12pt,fill:black,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:10mm,all:true),leading:lead,spacing:lead,justify:true)
  set page(paper:"a4",binding:left,margin:(inside:35mm,outside:15mm,top:25mm,bottom:25mm),numbering:none)
  if has(s("logo")){
    {
      show image:set image(alt:"University of Szczecin faculty logo and wordmark")
      show figure.where(kind:image):it=>{
        let parts=oni-parts(it)
        if parts==none{it}else{parts.body}
      }
      show figure.where(kind:image):set figure(numbering:none,outlined:false)
      align(center,s("logo"))
    }
  }else{
    linebox(school,size:18pt,weight:"bold",font:latin-sans)
    linebox(faculty,size:12pt,font:latin-sans)
  }
  v(60pt)
  linebox(dash(p("program")))
  v(34pt)
  linebox(upper(dash(nm)),size:14pt,weight:"bold")
  linebox([#tr("Nr albumu","Student ID"): #dash(p("student_id"))],size:11pt)
  v(22pt)
  linebox(meta.title,size:18pt,weight:"bold")
  v(36pt)
  block(width:100%,align(right,block(width:92mm,{
    set par(first-line-indent:0pt,justify:false)
    [#degree-name #tr("napisana pod kierunkiem:","written under the supervision of:")]
    parbreak()
    dash(p("supervisor"))
  })))
  v(32pt)
  if meta.keywords_list.len()>0{
    block(width:100%,{
      set par(first-line-indent:0pt,justify:false)
      strong(tr("Słowa kluczowe:","Keywords:"))
      parbreak()
      for keyword in meta.keywords_list{keyword;linebreak()}
    })
  }
  v(1fr)
  if not meta.is_blind{
    block(width:100%,align(right,block(width:52mm,align(center,[#line(length:50mm,stroke:.5pt)#linebreak()#text(size:10pt,tr("podpis promotora","supervisor’s signature"))]))))
    v(30pt)
  }
  linebox([Szczecin #dash(p("year"))])
  pagebreak()
  pagebreak()
  if not meta.is_blind{
    let declaration-title=tr("OŚWIADCZENIE","DECLARATION")
    let sig()={
      v(18pt)
      grid(columns:(1fr,1fr),align:(left,right),column-gutter:10mm,
        [Szczecin, #dash(p("date"))],
        block(width:60mm,align(center,[#line(length:55mm,stroke:.5pt)#linebreak()#text(size:10pt,tr("podpis studenta","student’s signature"))])))
    }
    let both(pl,english)=if en{[#english #linebreak() #text(size:10pt,pl)]}else{[#pl #linebreak() #text(size:10pt,english)]}
    {
      set par(first-line-indent:0pt,leading:3pt,spacing:4pt,justify:false)
      linebox(declaration-title,size:14pt,weight:"bold")
      linebox(tr("DECLARATION","OŚWIADCZENIE"),size:11pt)
      v(8pt)
      for (pl,english,value) in (
        ("Imię i nazwisko","Student first name and surname",nm),
        ("Nr albumu","Student ID",p("student_id")),
        ("Wydział","Faculty",faculty),
        ("Kierunek studiów","Field of study",p("program")),
        ("Profil studiów","Study profile",p("profile")),
        ("Rok studiów","Year of study",p("study_year")),
        ("Forma studiów","Form of study",p("study_form")),
        ("Poziom studiów","Level of study",if degree=="master"{tr("II stopnia","2nd cycle")}else{tr("I stopnia","1st cycle")}),
      ){
        [#tr(pl,english): #dash(value)]
        linebreak()
      }
      v(8pt)
      both([Oświadczam, że moja praca pt.:],[I hereby declare that my thesis under the following title:])
      parbreak()
      strong(meta.title)
      parbreak()
      for (i,pair) in (
        ([została napisana przeze mnie samodzielnie;],[was written independently by me;]),
        ([nie narusza praw autorskich w rozumieniu ustawy z dnia 4 lutego 1994 roku o prawie autorskim i prawach pokrewnych (Dz.U.2025.24 t.j.) oraz dóbr osobistych chronionych prawem;],[does not infringe any copyrights as defined by the Act of 4 February 1994 on Copyright and Related Rights (Uniform text: Journal of Law 2025, Item 24, i.e.) nor any personal rights protected by law;]),
        ([nie zawiera danych i informacji, które uzyskałem w sposób niedozwolony;],[does not contain any data or information obtained unlawfully;]),
        ([nie była podstawą nadania tytułu zawodowego ani mnie ani innej osobie.],[has not been used as the basis for awarding a professional title to me or any other person.])
      ).enumerate(){
        [#numbering("a.",i+1) #both(..pair)]
        parbreak()
      }
      both([Ponadto oświadczam, że treść pracy przedstawionej przeze mnie do egzaminu dyplomowego, przekazana w formie elektronicznej, jest identyczna z jej wersją drukowaną.],[Furthermore, I declare that the version of the thesis submitted for the diploma examination, submitted in electronic form is identical to the printed version.])
      sig()
    }
    pagebreak()
    {
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      linebox(declaration-title,size:14pt,weight:"bold")
      linebox(tr("DECLARATION","OŚWIADCZENIE"),size:11pt)
      v(35pt)
      [#tr("Imię i nazwisko","Student first name and surname"): #dash(nm)]
      linebreak()
      [#tr("Nr albumu","Student ID"): #dash(p("student_id"))]
      v(25pt)
      let consent=p("consent",default:"unspecified")
      let pl=if consent=="yes"{"Wyrażam zgodę"}else if consent=="no"{"Nie wyrażam zgody"}else{"Wyrażam zgodę / Nie wyrażam zgody"}
      let eng=if consent=="yes"{"I hereby consent"}else if consent=="no"{"I do not consent"}else{"I hereby consent / do not consent"}
      both([#pl na udostępnianie mojej pracy dyplomowej pt.:],[#eng to granting access to my diploma thesis under the following title:])
      parbreak()
      strong(meta.title)
      sig()
    }
    pagebreak()
  }
  set page(numbering:"1",number-align:center+bottom)
  let hn(..ns)={
    let values=ns.pos()
    if values.len()==1{[#tr("Rozdział","Chapter") #values.first().]}
    else{numbering("1.1.",..values)}
  }
  set heading(numbering:hn)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set align(left)
  show heading:set block(sticky:true,above:lead+6pt,below:lead+6pt)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:0pt,below:lead+12pt)
  let section(title,body,listed:true,newpage:true,owned-heading:false)={
    if newpage{pagebreak(weak:true)}
    let slot-nodes=if body.has("children"){body.children}else{(body,)}
    let slot-has-title=slot-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if owned-heading and slot-has-title{
      for it in slot-nodes{
      if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:listed);it}}else{it}
    }
    }else{
      heading(level:1,numbering:none,outlined:listed,title)
      body
    }
  }
  {
    set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
    heading(numbering:none,outlined:false,tr("Spis treści","Table of contents"))
    show outline.entry:e=>link(e.element.location(),e.indented(strong(e.prefix()),[ #strong(e.body()) #box(width:1fr,e.fill) #e.page()]))
    outline(title:none,depth:3,indent:12pt)
  }
  if has(s("abstract")){section(tr("Streszczenie","Abstract"),s("abstract"),listed:false)}
  if has(s("abstract-en")) and not en{
    section("Abstract",{set text(lang:"en");s("abstract-en")},listed:false)
  }
  if has(s("introduction")){section(tr("Wstęp","Introduction"),s("introduction"),owned-heading:true)}
  show: oni-figures.with(layout:q=>{
    q.captions
    q.body
    if q.note!=none{
      block(width:100%,{
        set text(size:10pt)
        set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
        align(left,[#tr("Źródło:","Source:") #q.note])
      })
    }
    q.footnotes
  })
  let fig-num(n)= [#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:tr([Rysunek],[Figure]),numbering:fig-num)
  show figure.where(kind:table):set figure(supplement:tr([Tabela],[Table]),numbering:fig-num)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,{
    set text(size:12pt,weight:"bold")
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:true)
    align(left,[#if it.numbering!=none{it.supplement;[ ];it.counter.display(it.numbering);[. ]}#it.body])
  })
  show figure:set block(above:lead,below:lead)
  set table(stroke:.5pt,align:left+top)
  show table:set text(size:12pt,weight:"regular")
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set math.equation(numbering:n=>[(#counter(heading).get().first().#n)],supplement:none)
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading{
      if e.numbering==none{link(it.target,e.body)}else{
        link(it.target,number-text(numbering(e.numbering,..counter(heading).at(e.location()).slice(0,e.level))).trim(".",at:end))
      }
    }else{it}
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  if has(s("body")){pagebreak(weak:true)}
  counter(heading).update(0)
  {
    show heading.where(level:1,numbering:hn):h=>{
      pagebreak(weak:true)
      reset()
      h
    }
    s("body")
  }
  if has(s("conclusion")){section(tr("Zakończenie","Conclusion"),s("conclusion"))}
  let entries=slots.at("bib_entries",default:())
  let other-types=("webpage","post-weblog","legislation","bill","legal_case","regulation","document")
  let regular=entries.filter(e=>e.at("type",default:"") not in other-types)
  let others=entries.filter(e=>e.at("type",default:"") in other-types)
  let bib(items)={
    let nn=items.enumerate().map(((i,e))=>e+(label:[#(i+1).]))
    oni-bib-default(mode:"grid",entries:nn,leading:lead,entry-spacing:lead)
  }
  if has(s("bib_manual")) or regular.len()>0 or (has(s("bibliography")) and entries.len()==0){
    section(tr("Bibliografia","Bibliography"),{
      if has(s("bib_manual")){s("bib_manual")}
      if regular.len()>0{bib(regular)}else if not has(s("bib_manual")) and entries.len()==0{s("bibliography")}
    })
  }
  if others.len()>0 or has(s("other-sources")){
    section(tr("Pozostałe źródła","Other sources"),{
      s("other-sources")
      if others.len()>0{bib(others)}
    })
  }
  let listing(title,target)=context if query(target).len()>0{
    section(title,{
      set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
      outline(title:none,target:target)
    })
  }
  let tabsel=selector(figure.where(kind:table,outlined:true)).before(<szczecin-appendix>)
  let figsel=selector(figure.where(kind:image,outlined:true)).before(<szczecin-appendix>)
  listing(tr("Spis tabel","List of tables"),tabsel)
  listing(tr("Spis rysunków","List of figures"),figsel)
  [#metadata(none)<szczecin-appendix>]
  if has(s("appendix")){
    section(tr("Załączniki","Appendices"),{
      counter(heading).update(0)
      set heading(numbering:"A.1")
      let app-num(n)=[#numbering("A",counter(heading).get().first()).#n]
      show figure.where(kind:image):set figure(numbering:app-num)
      show figure.where(kind:table):set figure(numbering:app-num)
      set math.equation(numbering:n=>[(#numbering("A",counter(heading).get().first()).#n)])
      show heading.where(level:1,numbering:"A.1"):h=>{reset();h}
      s("appendix")
    })
  }
}
