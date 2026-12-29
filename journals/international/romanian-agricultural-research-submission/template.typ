#import "/__oni__/prelude.typ": *
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],[ ])
  let au=meta.authors
  let mode=meta.at("export_part",default:"manuscript")
  set document(title:meta.title,author:if meta.is_blind{()}else{au.map(a=>a.name)})
  set page(paper:"a4",margin:(left:25mm,right:15mm,top:20mm,bottom:15mm),numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:1.8pt,spacing:7.8pt,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>upper(it)
  show heading:set par(justify:false,first-line-indent:0pt,leading:3pt)
  show heading:set block(sticky:true,above:14pt,below:6pt)
  show heading.where(level:2):set text(size:12pt,style:"italic")
  show heading.where(level:3):set text(size:12pt,weight:"regular",style:"italic")
  show heading.where(level:4):set text(size:12pt,weight:"regular",style:"italic")
  show figure.caption:set text(size:12pt)
  show figure.caption:set align(center)
  show figure.caption:set par(first-line-indent:0pt,leading:2pt)
  set table(align:left+top)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show ref:it=>{
    let e=it.element
    if e!=none and e.func()==heading and e.numbering=="A.1"{
      link(it.target,[Appendix #numbering("A.1",..counter(heading).at(e.location()).slice(0,e.level))])
    }else{it}
  }
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure(supplement:[Table])
  let field(t,b,numbered:false)=if has(b){heading(level:1,numbering:if numbered{"1.1"}else{none},t);b}
  let author-info()=if not meta.is_blind and au.len()>0{
    for (i,a) in au.enumerate(){
      [#a.name]
      let af=a.at("affiliation",default:"")
      let em=a.at("email",default:"")
      if has(af){[ #af]}
      if has(em){[ #em]}
      parbreak()
    }
  }
  let appendices()=if has(s("appendix")){
    heading(level:1,numbering:none,"Appendices")
    counter(heading).update(0)
    set heading(numbering:"A.1")
    let app(n)=[#numbering("A",counter(heading).get().first()).#n]
    show figure.where(kind:image):set figure(numbering:app)
    show figure.where(kind:table):set figure(numbering:app)
    set math.equation(numbering:n=>[(#app(n))])
    show heading.where(level:1,numbering:"A.1"):it=>{
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      it
    }
    s("appendix")
  }
  if mode=="cover-letter"{
    align(center,text(weight:"bold",[Cover letter]))
    par(justify: false, first-line-indent: 0pt, text(weight:"bold",meta.title))
    author-info()
    if has(s("cover-letter")){s("cover-letter")}
  }else{
    align(center,par(justify: false, first-line-indent: 0pt, text(weight:"bold",size:14pt,upper(meta.title))))
    align(center,author-info())
    if has(s("abstract")){block(width:100%,sticky:true,[*ABSTRACT*]);s("abstract")}
    if meta.keywords_list.len()>0{parbreak();[*KEYWORDS:* #meta.keywords_list.join(", ")]}
    field("ABBREVIATIONS",s("abbreviations"))
    field("INTRODUCTION",s("introduction"))
    s("body")
    field("CONCLUSIONS",s("conclusion"))
    if not meta.is_blind{field("ACKNOWLEDGEMENTS",s("acknowledgements")+s("funding"))}
    field("CONFLICT OF INTEREST",s("conflict-of-interest"))
    field("REFERENCES",s("bibliography"))
    appendices()
  }
}
