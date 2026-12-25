#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let names=if candidate==""{()}else{(candidate,)}
  let body=slots.body
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let children=seq(body)
  let has-headings=children.any(x=>x!=none and x.func()==heading)
  let work=children.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let sheet=(paper:"a4",margin:(top:30mm,bottom:25mm,left:30mm,right:20mm))
  let next()=pagebreak(weak:true)
  let c(t,size:16pt,font:zh-sans,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let note-mark(n)=context{
    let notes=query(footnote)
    let anchor=notes.find(f=>counter(footnote).at(f.location()).first()==n)
    let anchor-page=if anchor==none{here().page()}else{anchor.location().page()}
    let group=notes.filter(f=>f.location().page()==anchor-page)
    let idx=group.position(f=>counter(footnote).at(f.location()).first()==n)
    numbering("①",if idx==none{n}else{idx+1})
  }
  let continued=(page,last)=>if page>0{context{
    let t=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if t!=none and t.caption!=none{
      c([#t.supplement #numbering(t.numbering,..t.counter.at(t.location()))#h(.5em)#t.caption.body（续）],size:10.5pt,bold:true)
      v(6pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  show:oni-figures.with(layout:p=>{
    if p.above{
      show figure.caption:set text(font:latin-serif.slice(0,3)+zh-sans,size:10.5pt,weight:"bold")
      p.words
      block(sticky:true,above:6pt,below:6pt,p.captions)
      p.body
      if p.note!=none{block(above:4pt,align(left,text(p.note,font:zh-serif,size:9pt)))}
    }else{
      p.body
      if p.note!=none{block(above:4pt,align(center,text(p.note,font:zh-serif,size:9pt)))}
      block(above:6pt,below:6pt,p.captions)
    }
    p.footnotes
  })
  set document(title:meta.title,author:names)
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:6pt,spacing:6pt)
  set footnote(numbering:note-mark)
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  page(..sheet,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:10.5pt)
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:0pt)
    let field(v)=block(width:32mm,stroke:(bottom:.5pt),inset:(bottom:2pt),align(center,v))
    align(right,block(width:65mm,grid(columns:(26mm,1fr),row-gutter:10pt,column-gutter:2mm,align:(right+top,left+top),
      [单位代码],field("10006"),
      [学　　号],field(if meta.is_blind{""}else{g("student_id")}),
      [分 类 号],field(g("clc")))))
    v(42mm)
    align(center,image("assets/wordmark.png",width:128mm,alt:"北京航空航天大学 Beihang University"))
    v(18mm)
    c([毕业设计(论文)],size:36pt,font:zh-sans)
    v(20mm)
    c(meta.title,size:22pt,font:zh-sans)
    v(1fr)
    if not meta.is_blind and (candidate!="" or g("department")!="" or g("major")!="" or g("supervisor")!=""){
      set text(size:15pt,font:zh-serif)
      let values=(([学 院 名 称],g("department")),([专 业 名 称],g("major")),([学 生 姓 名],candidate),([指 导 教 师],g("supervisor")))
      align(center,block(width:114mm,grid(columns:(36mm,1fr),row-gutter:10pt,column-gutter:2mm,align:(left+top,left+top),..values.map(((k,v))=>(k,block(width:100%,stroke:(bottom:.5pt),inset:(bottom:2pt,x:3pt),align(left,v)))).flatten())))
      v(12mm)
      c(g("date"),size:15pt,font:zh-serif)
    }
    v(8mm)
  })
  if not meta.is_blind and has("task-book"){
    page(..sheet,header:none,footer:none,numbering:none,{
      set heading(outlined:false,numbering:none)
      s("task-book")
    })
  }
  if not meta.is_blind and (candidate!="" or has("declaration")){
    page(..sheet,header:none,footer:none,numbering:none,{
      c([本人声明],size:18pt,bold:true)
      v(50pt)
      set text(font:zh-serif,size:14pt)
      set par(first-line-indent:(amount:2em,all:true),leading:17pt,spacing:17pt)
      if has("declaration"){s("declaration")}else{
        [我声明，本论文及其研究工作是由本人在导师指导下独立完成的，在完成论文时所利用的一切资料均已在参考文献中列出。]
      }
      v(60pt)
      align(right,block(width:55mm,{
        set text(size:12pt)
        set par(first-line-indent:0pt,leading:10pt,spacing:12pt,justify:false)
        [作者：#candidate]
        parbreak()
        [签字：]
        parbreak()
        [时间：#g("date")]
      }))
    })
  }
  let header(fmt,marker)=context block(width:100%,{
    let start=query(marker).first(default:none)
    let number=if start!=none{here().page()-start.location().page()+1}else{counter(page).get().first()}
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:0pt,leading:2pt,spacing:0pt,justify:false)
    grid(columns:(1fr,auto,1fr),align:(left,center,right),
      [],[北京航空航天大学毕业设计（论文）],
      text([第 #numbering(fmt,number) 页],size:10.5pt))
    v(2pt)
    line(length:100%,stroke:.5pt)
  })
  let front-title(h,size:16pt,font:zh-sans,bold:false)={
    c(h,size:size,font:font,bold:bold)
    v(18pt)
  }
  if has("abstract") or has("abstract-en") or has-headings{
    set page(..sheet,header:header("I",<buaa-ug-front>),header-ascent:8mm,footer:none,numbering:"I")
    counter(page).update(1)
    [#metadata(none)<buaa-ug-front>]
    if has("abstract"){
      c(meta.title,size:16pt,font:zh-sans)
      if not meta.is_blind and (candidate!="" or g("supervisor")!=""){
        v(20pt)
        align(right,block(width:94mm,grid(columns:(26mm,1fr),row-gutter:10pt,align:(right+top,left+top),[学　　生：],candidate,[指导教师：],g("supervisor"))))
      }
      v(16pt)
      front-title([摘　　要])
      s("abstract")
      if meta.keywords_list.len()>0{
        v(12pt)
        set par(first-line-indent:0pt)
        [#text([关键词：],font:zh-sans,size:14pt)#meta.keywords_list.join("，")]
      }
      if has("abstract-en") or has-headings{next()}
    }
    if has("abstract-en"){
      c(g("title_en"),size:15pt,font:latin-serif,bold:true)
      set text(font:latin-serif,size:12pt,lang:"en")
      if not meta.is_blind and (g("author_en")!="" or g("supervisor_en")!=""){
        v(12pt)
        align(right,block(width:64mm,grid(columns:(21mm,1fr),align:(right+top,left+top),row-gutter:6pt,[Author:],g("author_en"),[Tutor:],g("supervisor_en"))))
      }
      v(18pt)
      front-title([Abstract],font:latin-serif,bold:true)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{
        v(12pt)
        set par(first-line-indent:0pt)
        [#text([Key words: ],font:latin-serif,size:14pt,weight:"bold")#meta.keywords_en_list.join(", ")]
      }
      if has-headings{next()}
    }
    if has-headings{
      front-title([目　　　录],bold:true)
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry.where(level:1):set text(font:latin-serif.slice(0,3)+zh-sans,weight:"bold")
      show outline.entry:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
      outline(title:none,depth:3,indent:1em)
      next()
    }
  }
  set page(..sheet,header:if work{header("1",<buaa-ug-body>)}else{none},header-ascent:8mm,footer:none,numbering:if work{"1"}else{none})
  if work{
    counter(page).update(1)
    [#metadata(none)<buaa-ug-body>]
  }
  let heading-num(..ns)={
    let n=ns.pos()
    let k=n.last()
    if g("heading_style")=="humanities"{
      if n.len()==1{numbering("一、",k)}else if n.len()==2{numbering("（一）",k)}else{numbering("1.",k)}
    }else if g("heading_style")=="foreign"{
      if n.len()==1{numbering("I.",k)}else if n.len()==2{numbering("A.",k)}else{numbering("a.",k)}
    }else{numbering("1.1",..n)}
  }
  set heading(numbering:heading-num)
  show heading:set text(font:latin-serif.slice(0,3)+zh-sans,size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:0pt,justify:false)
  show heading:set block(above:8pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set block(above:25pt,below:25pt,sticky:true)
  show heading.where(level:1):set align(center)
  let chapter-num(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:3pt,spacing:0pt)
  set table(inset:4pt,align:center+horizon)
  set math.equation(supplement:[式],numbering:n=>[(#chapter-num(n))],number-align:right)
  show math.equation.where(block:true):set block(above:6pt,below:6pt)
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2025-numeric","china-national-standard-gb-t-7714-2015-numeric","chinese-gb7714-2005-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let section-start()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  let unnumbered=false
  for x in children{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{next()}
      first=false
      section-start()
      unnumbered=x.body==[结论]
    }
    if unnumbered and x.func()==heading{
      set heading(numbering:none)
      x
    }else{x}
  }
  let end(t)={next();heading(t,numbering:none,outlined:true)}
  if not meta.is_blind and has("acknowledgements"){end([致谢]);s("acknowledgements")}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:6pt,entry-spacing:6pt)
  }
  if has("appendix"){
    next()
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{[附录#numbering("A",n.first())]}else{numbering("A.1",..n)}
    })
    let app-num(n)=numbering("A1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let parts=seq(s("appendix"))
    if not parts.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){
      heading([附录A],numbering:none,outlined:true)
    }
    for x in parts{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{section-start()}
      x
    }
  }
}
