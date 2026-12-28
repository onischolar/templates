#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let names=if not meta.is_blind{meta.authors.map(a=>a.name).join(", ")}else{""}
  set text(font:latin-serif,size:12pt,lang:"hu",top-edge:1em,bottom-edge:0pt)
  set document(title:meta.title,author:if has(names){(names,)}else{()})
  set page(paper:"a4",margin:25mm,numbering:none)
  set par(justify:true,leading:8.7pt,spacing:14.7pt,first-line-indent:0pt)
  let coverline(x,size:14pt,bold:false)=block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:4pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},x))
  })
  v(1fr)
  coverline("SZAKDOLGOZAT",size:20pt,bold:true)
  v(1fr)
  if has(names){align(right,text(size:12pt,weight:"bold",names))}
  if has(p("year")){align(center,p("year"))}
  pagebreak(weak:true)
  coverline("Budapesti Corvinus Egyetem",size:16pt,bold:true)
  if has(names){coverline(names)}
  if has(p("program")){coverline(p("program"))}
  if has(p("degree")){coverline(p("degree"))}
  if has(p("specialization")){coverline(p("specialization"))}
  v(1fr)
  coverline(meta.title,size:18pt,bold:true)
  v(1fr)
  if not meta.is_blind and has(p("supervisor")){align(right,[Konzulens: #p("supervisor")])}
  if has(p("year")){coverline(p("year"),size:12pt)}
  let more=("abstract","abstract-en","acknowledgements","abbreviations","introduction","body","conclusion","bibliography","appendix").any(k=>has(s(k)))
  if more{
    pagebreak(weak:true)
    set page(numbering:"1",number-align:center+bottom)
    set heading(numbering:"1.1")
    show heading:set text(size:12pt,weight:"bold")
    show heading:set block(sticky:true,above:19pt,below:10pt)
    show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
    show heading.where(level:1):set text(size:14pt)
    show heading.where(level:4):set text(style:"italic")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    let app-image(n)=[#app(n). ábra]
    let app-table(n)=[#app(n). táblázat]
    show ref:it=>{
      let e=it.element
      if e!=none and e.func()==heading and e.numbering=="A.1"{
        link(it.target,[Függelék #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
       }else if e!=none and e.func()==figure and e.numbering!=none and e.kind in (image,table){
        let n=counter(figure.where(kind:e.kind)).at(e.location()).first()
        let q=if e.numbering in (app-image,app-table) {
          [#numbering("A",counter(heading).at(e.location()).first()).#n. #if e.kind==image{[ábra]}else{[táblázat]}]
        }else{numbering(e.numbering,n)}
        link(it.target,q)
      }else{it}
    }
    outline(title:"Tartalomjegyzék",depth:3)
    let section(title,body,newpage:false)={
      if newpage{pagebreak(weak:true)}
      heading(level:1,numbering:none,title)
      body
    }
    if has(s("abstract")) or meta.keywords_list.len()>0{
      section("Összefoglalás",{
        s("abstract")
        if meta.keywords_list.len()>0{parbreak();[Kulcsszavak: #meta.keywords_list.join(", ")]}
      },newpage:true)
    }
    if has(s("abstract-en")){
      section("Abstract",{
        set text(lang:"en")
        if has(p("title_en")){strong(p("title_en"));parbreak()}
        s("abstract-en")
        if has(p("keywords_en")){parbreak();[Keywords: #p("keywords_en")]}
      },newpage:true)
    }
    if not meta.is_blind and has(s("acknowledgements")){section("Köszönetnyilvánítás",s("acknowledgements"))}
    if has(s("abbreviations")){section("Rövidítések jegyzéke",s("abbreviations"))}
    show figure.where(kind:image):set figure(supplement:[],numbering:n=>[#n. ábra])
    show figure.where(kind:table):set figure(supplement:[],numbering:n=>[#n. táblázat])
    show figure.caption:set text(size:11pt)
    show figure.caption:set block(width:100%,sticky:true,above:4pt,below:4pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show figure.caption:set align(center)
    set table(align:left+top)
    show table:set par(justify:false,first-line-indent:0pt,leading:3pt)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(justify:true,first-line-indent:0pt,leading:2pt)
    show list:set par(leading:2pt,spacing:3pt)
    show enum:set par(leading:2pt,spacing:3pt)
    set math.equation(numbering:"(1)")
    if has(s("introduction")){heading(level:1,"Bevezetés");s("introduction")}
    s("body")
    if has(s("conclusion")){heading(level:1,"Következtetések");s("conclusion")}
    if has(s("bibliography")){section("Irodalomjegyzék",{set par(justify:false);s("bibliography")},newpage:true)}
    if has(s("appendix")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,"Függelék")
      counter(heading).update(0)
      set heading(numbering:"A.1")
      show figure.where(kind:image):set figure(numbering:app-image)
      show figure.where(kind:table):set figure(numbering:app-table)
      set math.equation(numbering:n=>[(#app(n))])
      show heading.where(level:1,numbering:"A.1"):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
  }
}
