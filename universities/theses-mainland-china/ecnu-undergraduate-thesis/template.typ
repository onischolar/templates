#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let duplex=g("duplex")==true
  let english=meta.lang.starts-with("en")
  let paper=(paper:"a4",margin:(top:25mm,bottom:20mm,left:30mm,right:25mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let full=candidate!="" or work or has("abstract") or has("abstract-en")
  let centered(t,size:14pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let cont=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))#(if english{" (continued)"}else{"（续）"})],size:10.5pt)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:cont)
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:7pt,below:6pt,p.captions)
      p.body
    }else{
      p.body
      block(above:6pt,below:7pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:9pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:if english{latin-serif}else{zh-serif},size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  let zh-title=if english{g("title_zh")}else{meta.title}
  let en-title=if english{meta.title}else{g("title_en")}
  let line-field(v)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt,x:2pt),align(left,v))
  let cover-e(eng)={
    set text(font:if eng{latin-serif}else{zh-serif},size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    v(18mm)
    centered(if eng{[East China Normal University]}else{[华东师范大学]},size:20pt,font:if eng{latin-serif}else{zh-serif},bold:true)
    v(12mm)
    centered(if eng{[Undergraduate Thesis]}else{[本科生毕业论文（设计）]},size:24pt,font:if eng{latin-serif}else{zh-sans},bold:true)
    v(32mm)
    centered(if eng{en-title}else{zh-title},size:20pt,font:if eng{latin-serif}else{zh-sans},bold:true)
    v(20mm)
    if not meta.is_blind{
      grid(columns:(if eng{42mm}else{32mm},1fr),row-gutter:10pt,align:left+top,
        if eng{[Name]}else{[姓　　名]},line-field(if eng{g("author_en")}else{candidate}),
        if eng{[Student ID]}else{[学　　号]},line-field(g("student_id")),
        if eng{[Class]}else{[班　　级]},line-field(g("class_name")),
        if eng{[School]}else{[院　　系]},line-field(if eng{g("department_en")}else{g("department")}),
        if eng{[Major]}else{[专　　业]},line-field(if eng{g("major_en")}else{g("major")}),
        if eng{[Supervisor]}else{[指导教师]},line-field(if eng{g("supervisor_en")}else{g("supervisor")}),
        if eng{[Academic title]}else{[职　　称]},line-field(if eng{g("supervisor_title_en")}else{g("supervisor_title")}))
    }
    v(1fr)
    centered(if eng{g("date_en")}else{g("date")},size:14pt,font:if eng{latin-serif}else{zh-serif})
  }
  page(..paper,header:none,footer:none,numbering:none,cover-e(if not full{english}else{false}))
  if full{page(..paper,header:none,footer:none,numbering:none,cover-e(true))}
  if not meta.is_blind{
    if has("declaration"){page(..paper,header:none,footer:none,numbering:none,s("declaration"))}
    if has("authorization"){page(..paper,header:none,footer:none,numbering:none,s("authorization"))}
  }
  let folio=context{
    if query(<ecnu-before-blank>).any(m=>m.location().page()==here().page()-1) and query(<ecnu-after-blank>).any(m=>m.location().page()==here().page()+1){return}
    align(right,text(str(counter(page).get().first()),font:latin-serif,size:10.5pt))
  }
  let recto()={
    [#metadata(none)<ecnu-before-blank>]
    pagebreak(to:"odd",weak:true)
    [#metadata(none)<ecnu-after-blank>]
  }
  let section(t,listed:true)={
    show heading:it=>block(sticky:true,above:6pt,below:6pt,centered(it.body,size:12pt,font:if english{latin-serif}else{zh-sans},bold:true))
    heading(t,numbering:none,outlined:listed)
  }
  if heads{
    if duplex{recto()}
    set page(..paper,footer:folio,numbering:"1")
    counter(page).update(1)
    section(if english{[Contents]}else{[目　录]},listed:false)
    show outline.entry:set text(size:12pt)
    show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    outline(title:none,depth:5,indent:1em)
    if g("lists")==true{
      section(if english{[List of Figures]}else{[插图目录]},listed:false)
      outline(title:none,target:figure.where(kind:image))
      section(if english{[List of Tables]}else{[表格目录]},listed:false)
      outline(title:none,target:figure.where(kind:table))
    }
  }
  if work or has("abstract") or has("abstract-en"){
    if heads{pagebreak(weak:true)}
  }
  set page(..paper,footer:if work or has("abstract") or has("abstract-en"){folio}else{none},numbering:if work or has("abstract") or has("abstract-en"){"1"}else{none})
  if not heads and (work or has("abstract") or has("abstract-en")){counter(page).update(1)}
  if has("abstract"){
    centered(zh-title,size:15pt,font:zh-sans,bold:true)
    set text(size:10.5pt,font:zh-serif)
    set par(leading:5.25pt,spacing:5.25pt)
    block([#strong([摘要：])#s("abstract")])
    if meta.keywords_list.len()>0{block(above:5.25pt,[#strong([关键词：])#meta.keywords_list.join("；")])}
  }
  if has("abstract-en"){
    centered(en-title,size:15pt,font:latin-serif,bold:true)
    set text(size:10.5pt,font:latin-serif,lang:"en")
    set par(leading:5.25pt,spacing:5.25pt)
    block([#strong([Abstract: ])#s("abstract-en")])
    if meta.keywords_en_list.len()>0{block(above:5.25pt,[#strong([Keywords: ])#meta.keywords_en_list.join("; ")])}
  }
  let heading-numbering(..ns)={
    let n=ns.pos()
    let a=n.last()
    let l=n.len()
    if english{
      if l==1{numbering("A.",a)}else if l==2{numbering("(A)",a)}else if l==3{numbering("a.",a)}else if l==4{numbering("(a)",a)}else{numbering("a)",a)}
    }else{
      if l==1{numbering("一、",a)}else if l==2{numbering("（一）",a)}else if l==3{numbering("1.",a)}else if l==4{numbering("（1）",a)}else{numbering("1）",a)}
    }
  }
  set heading(numbering:heading-numbering)
  show heading:set text(font:if english{latin-serif}else{zh-sans},size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[图]},numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]},numbering:"1",gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt,font:zh-serif)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(size:10.5pt,font:zh-serif)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:if english{[Equation]}else{[式]},numbering:"(1)",number-align:right)
  set footnote(numbering:"[1]")
  show footnote.entry:set text(size:9pt)
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric","china-national-standard-gb-t-7714-2025-numeric","chinese-gb7714-2005-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  slots.body
  let end(t)={pagebreak(weak:true);section(t)}
  if has("bibliography"){
    end(if english{[References]}else{[参考文献]})
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[#(if english{"Appendix"}else{"附录"}) #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
      }
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end(if english{[Acknowledgements]}else{[致谢]});s("acknowledgements")}
  if has("notes"){end(if english{[Notes]}else{[注释]});s("notes")}
}
