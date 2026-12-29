#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let blind=meta.is_blind
  let aa=if blind{()}else{meta.authors}
  let val(a,k)=a.at(k,default:"")
  let got(k)=meta.at(k,default:"")
  let has(k)=k in slots
  let face=zh-serif+latin-serif
  let sans=zh-sans+latin-serif
  let fang=zh-fangsong+latin-serif
  let units-of(a)=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(u=>u!="").dedup()
  let units=aa.map(units-of).flatten().dedup()
  let unit-line(u,en)=if not en{u}else{aa.map(a=>a.at("affiliation_list",default:())).flatten().filter(x=>x.at("name",default:"")==u).map(x=>x.at("name_en",default:"")).filter(x=>x!=none and x!="").at(0,default:"")}
  let mid(c)=block(width:100%,{set par(first-line-indent:0pt,justify:false);align(center,c)})
  let para(c)=block(width:100%,{set par(first-line-indent:0pt);c})
  let people(en:false)={
    let key=if en{"name_en"}else{"name"}
    let field=if en{"affiliation_en"}else{"affiliation"}
    let authors=aa.filter(a=>val(a,key)!="")
    if authors.len()>0{
      mid(text(font:if en{latin-serif}else{fang},size:if en{10pt}else{14pt},
        authors.map(a=>{
          let n=units-of(a).map(u=>str(units.position(x=>x==u)+1)).join(",")
          [#val(a,key)#super([#if units.len()>1 and n!=""{n}#if val(a,"corresponding")==true{text("**")}])]
        }).join(if en{", "}else{"，"})))
      for (n,u) in units.enumerate(){
        let line=unit-line(u,en)
        if line!=""{mid(text(size:9pt,style:if en{"italic"}else{"normal"},
          [#if units.len()>1{super(str(n+1));h(.4em)}#line]))}
      }
    }
  }
  let first-note={
    if got("received")!=""{[收稿日期：#got("received")];h(1em)}
    if got("revised")!=""{[修回日期：#got("revised")]}
    if got("funding")!=""{linebreak();[#text("*") #got("funding")]}
    let mail=aa.filter(a=>val(a,"corresponding")==true).map(a=>val(a,"email")).filter(x=>x!="").dedup()
    if mail.len()>0{linebreak();[#text("**") E-mail: #mail.map(x=>link("mailto:"+x,x)).join("; ")]}
    if has("author-contact"){linebreak();slots.at("author-contact")}
  }
  set document(title:meta.title,author:aa.map(a=>a.name))
  set page(width:210mm,height:285mm,margin:(x:24mm,y:22.5mm),columns:2)
  set columns(gutter:21pt)
  set text(font:face,size:10.5pt,lang:"zh",top-edge:.8em,bottom-edge:-.2em)
  set par(first-line-indent:(amount:2em,all:true),leading:.2em,spacing:3pt,justify:true)
  show regex("[!-~]{50,}"):x=>x.text.clusters().chunks(10).map(a=>a.join("")).join(sym.zws)
  let front=block(width:100%,{
  v(3*12.6pt)
  mid(text(meta.title,font:sans,size:16pt,weight:"bold")+
    (if not blind and first-note!=[]{super(text("*"))}else{[]}))
  if got("subtitle")!=""{mid(text(got("subtitle"),font:sans,size:14pt,weight:"bold"))}
  v(12.6pt); people()
  pad(x:18pt,{
    set text(size:9pt)
    if has("abstract"){para([#text([摘 要],font:sans,weight:"bold")#h(1em)#slots.abstract])}
    if meta.keywords_list.len()>0{para([#text([关键词],font:sans,weight:"bold")#h(1em)#meta.keywords_list.join("，")])}
  })
  if got("title_en")!=""{v(8pt);mid(text(got("title_en"),font:latin-serif,size:14pt,weight:"bold"))}
  people(en:true)
  {
    set text(font:latin-serif+zh-serif,size:10pt,lang:"en")
    if has("abstract-en"){v(10pt);para([*Abstract*#h(1em)#slots.at("abstract-en")])}
    if meta.keywords_en_list.len()>0{para([*Keywords*#h(1em)#meta.keywords_en_list.join(", ")])}
  }
  v(7pt)
  })
  let notes=if not blind and first-note!=[]{block(width:100%,{
    set text(size:8pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
    line(length:36mm,stroke:.4pt);v(3pt);first-note
  })}else{[]}
  context{
    if measure(front,width:162mm).height>215mm{
      set page(columns:1)
      if notes!=[]{place(bottom,float:true,clearance:3pt,notes)}
      front
    }else{
      place(top,scope:"parent",float:true,clearance:0pt,front)
      if notes!=[]{place(bottom,scope:"parent",float:true,clearance:3pt,notes)}
    }
  }
  set footnote.entry(separator:line(length:36mm,stroke:.4pt),clearance:5pt,gap:3pt,indent:0pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt)
  set heading(numbering:"1.1")
  show heading:it=>{
    let a=it.level
    block(above:7pt,below:4pt,sticky:true,
      para(text(it,font:if a < 3{sans}else{face},weight:if a < 3{"bold"}else{"regular"},size:if a==1{14pt}else{10.5pt})))
  }
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:4pt)
  show ref:r=>context{
    let e=r.element
    if e!=none and e.func()==figure and e.kind in (image,table) and e.numbering!=none{
      let n=numbering(e.numbering,..counter(figure.where(kind:e.kind)).at(e.location()))
      link(e.location(),if e.kind==table{[表#n]}else{[图#n]})
    }else{r}
  }
  set figure.caption(separator:h(.6em))
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure(supplement:[Table])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set text(font:latin-serif,size:9pt)
  show figure.caption:set par(first-line-indent:0pt,spacing:0pt,leading:2pt,justify:false)
  show figure.caption:set align(center)
  set table(stroke:none,align:center+horizon,inset:(x:2pt,y:2pt))
  show table:set text(font:latin-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:2pt,spacing:0pt)
  set table(stroke: (_,y)=>if y==0{(top:.7pt,bottom:.4pt)})
  show raw:set text(font:mono-stack,size:9pt)
  show raw.where(block:true):oni-raw-block
  v(8pt)
  slots.body
  if not blind and has("acknowledgements"){para([*致谢*#h(.6em)#slots.acknowledgements])}
  set page(columns:1)
  if slots.bibliography!=none and slots.bibliography!=[]{
    v(7pt);mid(text([REFERENCES],font:latin-serif,weight:"bold",size:10pt))
    render-bib(slots.bibliography,size:9pt,leading:.2em,entry-spacing:2pt)
  }
  if has("appendix"){set heading(numbering:"A.1");counter(heading).update(0);slots.appendix}
  if has("graphical-abstract"){
    pagebreak(weak:true);mid(strong[图文摘要])
    show figure.where(kind:image):f=>mid(f.body)
    para(slots.at("graphical-abstract"))
  }
}
