#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let p(k)=meta.at(k,default:"")
  let has(x)=x not in (none,"",[],[ ])
  let ro=meta.at("lang",default:"ro").starts-with("ro")
  let l(r,e)=if ro{r}else{e}
  let author=if not meta.is_blind{meta.authors.map(a=>a.name).join(", ")}else{""}
  let degree=if p("degree")=="master"{l("Lucrare de disertație","Dissertation")}else{l("Lucrare de licență","BA Graduation Thesis")}
  let font=("Times New Roman",)+latin-serif
  set document(title:meta.title,author:if has(author){(author,)}else{()})
  set text(font:font,size:12pt,lang:l("ro","en"),top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:1cm,leading:8.7pt,spacing:8.7pt)
  set page(paper:"a4",margin:25.4mm,numbering:none)
  let line(x,size:14pt,bold:false)=block(width:100%,{
    set par(justify:false,first-line-indent:0pt,leading:4pt)
    align(center,text(size:size,weight:if bold{"bold"}else{"regular"},x))
  })
  let header()={
    line(l("UNIVERSITATEA BABEȘ-BOLYAI","BABEȘ-BOLYAI UNIVERSITY"),size:20pt,bold:true)
    line(l("Facultatea de Științe Economice și Gestiunea Afacerilor","Faculty of Economics and Business Administration"),size:18pt,bold:true)
    if has(p("program")){line(p("program"),size:16pt,bold:true)}
  }
  let cover-bottom()={
    if has(author){line(l("Absolvent,","Graduate,"));line(author,bold:true)}
    if not meta.is_blind and has(p("supervisor")){v(8mm);line(l("Coordonator științific,","Supervisor,"));line(p("supervisor"))}
    v(1fr)
    if has(p("year")){line(p("year"),bold:true)}
  }
  header()
  v(1fr)
  line(degree,size:34pt,bold:true)
  v(1fr)
  cover-bottom()
  pagebreak(weak:true)
  counter(page).update(1)
  header()
  v(1fr)
  line(degree,size:26pt,bold:true)
  v(7mm)
  line(meta.title,size:20pt)
  v(1fr)
  cover-bottom()
  let more=("abstract","abbreviations","introduction","body","conclusion","bibliography","appendix").any(k=>has(s(k)))
  if more{
    pagebreak(weak:true)
    set page(numbering:"i",number-align:center+bottom)
    set heading(numbering:none)
    show heading:set text(size:14pt,weight:"bold")
    show heading:set block(sticky:true,above:0pt,below:18pt)
    show heading:set par(justify:false,first-line-indent:0pt,leading:4pt)
    if has(s("abstract")){
      v(1fr)
      heading(level:1,numbering:none,outlined:false,l("Rezumat","Abstract"))
      s("abstract")
      if meta.keywords_list.len()>0{parbreak();[#l("Cuvinte-cheie","Keywords"): #meta.keywords_list.join(", ")]
      }
      v(1fr)
      pagebreak(weak:true)
    }
    {
      set text(size:11pt)
      set par(leading:1.65pt,spacing:1.65pt,justify:false,first-line-indent:0pt)
      show outline.entry:it=>link(it.element.location(),block(width:100%,inset:(left:(it.level - 1)*12pt),{
        set par(justify:false,first-line-indent:0pt,leading:1.65pt)
        [#it.prefix() #it.body() #h(.25em)#box(width:1fr,it.fill)#h(.25em)#it.page()]
      }))
      outline(title:l("Cuprins","Contents"),depth:3)
    }
    if has(s("abbreviations")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,l("Abrevieri","Abbreviations"))
      s("abbreviations")
    }
    context if query(figure.where(kind:image,outlined:true)).len()+query(figure.where(kind:table,outlined:true)).len()>=10{
      pagebreak(weak:true)
      heading(level:1,numbering:none,l("Lista tabelelor și figurilor","List of Tables and Figures"))
      set text(size:11pt)
      set par(leading:1.65pt,spacing:1.65pt,first-line-indent:0pt)
      [#l("Tabele","Tables"):]
      outline(title:none,target:figure.where(kind:table,outlined:true))
      [#l("Figuri","Figures"):]
      outline(title:none,target:figure.where(kind:image,outlined:true))
    }
    pagebreak(weak:true)
    counter(page).update(1)
    set page(numbering:"1",number-align:center+bottom)
    let chapter(..ns)=if ns.pos().len()==1{numbering("1.",..ns.pos())}else{numbering("1.1",..ns.pos())}
    set heading(numbering:chapter)
    show ref:it=>{
      let e=it.element
      if e!=none and e.func()==heading and e.numbering==chapter{
        link(it.target,[#if e.level==1{l("Capitolul","Chapter")}else{l("Subcapitolul","Section")} #numbering("1.1",..counter(heading).at(e.location()).slice(0,e.level))])
      }else{it}
    }
    show heading.where(level:1,numbering:chapter):h=>{pagebreak(weak:true);h}
    show heading.where(level:2):set text(size:13pt,weight:"bold")
    show heading.where(level:2):set block(above:20.7pt,below:6pt)
    show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:3):set align(center)
    show heading.where(level:3):set block(width:100%,above:20.7pt,below:6pt)
    show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
    show heading.where(level:4):set block(above:15pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:l("Figura","Figure"))
    show figure.where(kind:table):set figure(supplement:l("Tabel","Table"))
    show figure.caption:set text(size:11pt)
    show figure.caption:set par(justify:false,first-line-indent:0pt,leading:1.65pt)
    show figure.caption:set block(width:100%,sticky:true,above:6pt,below:6pt)
    show figure.where(kind:table):set align(center)
    show figure.caption.where(position:top):set align(center)
    show figure.caption.where(position:bottom):set align(left)
    set table(align:left+top)
    show table:set text(size:11pt)
    show table:set par(leading:1.65pt,first-line-indent:0pt,justify:false)
    show footnote.entry:set text(size:10pt)
    show footnote.entry:set par(justify:true,first-line-indent:0pt,leading:1.5pt)
    set math.equation(numbering:"(1)")
    let section(title,body)=if has(body){pagebreak(weak:true);heading(level:1,numbering:none,title);body}
    section(l("Introducere","Introduction"),s("introduction"))
    s("body")
    section(l("Concluzii","Conclusions"),s("conclusion"))
    if has(s("bibliography")){
      section(l("Bibliografie","References"),{
        set text(size:11pt)
        set par(justify:true,first-line-indent:0pt,leading:8pt,spacing:8pt,hanging-indent:1cm)
        s("bibliography")
      })
    }
    if has(s("appendix")){
      pagebreak(weak:true)
      heading(level:1,numbering:none,l("Anexe","Appendices"))
      counter(heading).update(0)
      let annex(..ns)=[#l("Anexa","Appendix") #numbering("1.1",..ns.pos()).]
      set heading(numbering:annex)
      show ref:it=>{
        let e=it.element
        if e!=none and e.func()==heading and e.numbering==annex{
          link(it.target,[#l("Anexa","Appendix") #numbering("1.1",..counter(heading).at(e.location()).slice(0,e.level))])
        }else{it}
      }
      let app(n)=[#counter(heading).get().first().#n]
      show figure.where(kind:image):set figure(numbering:app)
      show figure.where(kind:table):set figure(numbering:app)
      set math.equation(numbering:n=>[(#app(n))])
      show heading.where(level:1,numbering:annex):it=>{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }
      s("appendix")
    }
  }
}
