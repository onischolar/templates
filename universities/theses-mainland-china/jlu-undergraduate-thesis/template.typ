#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let size=if g("body_size")=="14"{14pt}else{12pt}
  let duplex=g("duplex")==true
  let paper=(paper:"a4",margin:(top:25mm,bottom:25mm,x:30mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let parts=seq(slots.body)
  let heads=parts.any(x=>x!=none and x.func()==heading)
  let work=parts.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let complete=candidate!="" or work or has("abstract") or has("abstract-en")
  let centered(t,size:14pt,font:zh-serif,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))（续）],size:10.5pt,font:zh-sans,bold:true)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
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
  set text(font:zh-serif,size:size,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:size*.5,spacing:size*.5)
  let under(t)=block(width:100%,stroke:(bottom:.5pt),inset:(x:2pt,bottom:4pt),align(left,t))
  page(..paper,header:none,footer:none,numbering:none,{
    set text(font:zh-serif,size:14pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    align(left,image("seal.png",width:28mm,alt:"吉林大学校徽"))
    align(center,image("wordmark.png",width:67mm,alt:"吉林大学"))
    v(8mm)
    centered([本科生毕业论文（设计）],size:26pt,bold:true)
    v(18mm)
    grid(columns:(27mm,1fr),row-gutter:10pt,align:left+top,
      [中文题目],under(align(center,text(meta.title,size:18pt))),
      [英文题目],under(align(center,text(g("title_en"),font:latin-serif,size:16pt))))
    v(17mm)
    if not meta.is_blind{
      grid(columns:(24mm,1fr,13mm,18mm,13mm,35mm),column-gutter:1mm,align:left+top,
        [学生姓名],under(candidate),[班级],under(g("class_name")),[学号],under(g("student_id")))
      v(10pt)
      grid(columns:(24mm,1fr),row-gutter:10pt,align:left+top,
        [学　院],under(g("department")),[专　业],under(g("major")))
      v(10pt)
      grid(columns:(24mm,1fr,15mm,38mm),align:left+top,[指导教师],under(g("supervisor")),[职称],under(g("supervisor_title")))
    }
    v(1fr)
    centered(g("date"),size:16pt)
    v(4mm)
  })
  if complete and not meta.is_blind and (candidate!="" or has("declaration") or has("authorization")){
    page(..paper,header:none,footer:none,numbering:none,{
      centered([吉林大学学士学位论文（设计）承诺书],size:18pt,bold:true)
      v(24pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重承诺：所呈交的学士学位毕业论文（设计），是本人在指导教师的指导下，独立进行实验、设计、调研等工作基础上取得的成果。除文中已经注明引用的内容外，本论文（设计）不包含任何其他个人或集体已经发表或撰写的作品成果。对本人实验或设计中做出重要贡献的个人或集体，均已在文中以明确的方式注明。本人完全意识到本承诺书的法律结果由本人承担。]
      }
      v(30pt)
      align(right,[作者签名：　　　　　　　　　])
      align(right,[日期：　　　年　　月　　日])
    })
    if has("authorization"){page(..paper,header:none,footer:none,numbering:none,s("authorization"))}
  }
  let folio(fmt)=context{
    if query(<jlu-recto-before>).any(m=>m.location().page()==here().page()-1) and query(<jlu-recto-after>).any(m=>m.location().page()==here().page()+1){return}
    let n=counter(page).get().first()
    align(if duplex and calc.even(n){left}else{right},text(numbering(fmt,n),font:latin-serif,size:10.5pt))
  }
  let section(t,listed:true,font:zh-serif,bold:false)={
    show heading:it=>block(sticky:true,above:size*.5,below:size*.5,centered(it.body,size:size+2pt,font:font,bold:bold))
    heading(t,numbering:none,outlined:listed)
  }
  if has("preface") or has("abstract") or has("abstract-en") or heads{
    set page(..paper,header:none,footer:folio("I"),numbering:"I")
    counter(page).update(1)
    if has("preface"){
      section([前　言],listed:false)
      s("preface")
      if has("abstract") or has("abstract-en"){pagebreak(weak:true)}
    }
    if has("abstract"){
      section([摘　要],listed:false)
      s("abstract")
      if meta.keywords_list.len()>0{
        v(size*1.5)
        block({set par(first-line-indent:0pt);strong([关键词：])})
        [#h(2em)#meta.keywords_list.join("；")]
      }
    }
    if has("abstract-en"){
      if has("abstract"){v(16pt)}
      section([Abstract],listed:false,font:latin-serif)
      {
        set text(font:latin-serif,lang:"en")
        s("abstract-en")
        if meta.keywords_en_list.len()>0{
          v(size*1.5)
          block({set par(first-line-indent:0pt);strong([Keywords:])})
          [#h(2em)#meta.keywords_en_list.join("; ")]
        }
      }
    }
    if heads{
      pagebreak(weak:true)
      section([目　录],listed:false,font:zh-sans)
      show outline.entry:set text(font:zh-serif,size:14pt)
      show outline.entry:set par(first-line-indent:0pt,leading:7pt,spacing:7pt)
      outline(title:none,depth:4,indent:1em)
      if g("lists")==true{
        pagebreak(weak:true)
        section([插图清单],listed:false)
        outline(title:none,target:figure.where(kind:image))
        section([附表清单],listed:false)
        outline(title:none,target:figure.where(kind:table))
      }
      if has("symbols"){pagebreak(weak:true);section([符号及缩略语表],listed:false);s("symbols")}
    }
  }
  if work{
    if duplex{
      [#metadata(none)<jlu-recto-before>]
      pagebreak(to:"odd",weak:true)
      [#metadata(none)<jlu-recto-after>]
    }else{pagebreak(weak:true)}
  }
  set page(..paper,header:none,footer:if work{folio("1")}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[第#n.first()章]}else{numbering("1.1",..n)}})
  show heading:set text(font:zh-serif,size:size,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false,leading:size*.5,spacing:0pt)
  show heading:set block(above:size*.5,below:size*.5,sticky:true)
  show heading.where(level:1):set text(size:size+2pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(size:size+1pt)
  let chapter-num(n)=[#counter(heading).get().first().#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:chapter-num,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:chapter-num,gap:6pt)
  show figure:set block(above:7pt,below:7pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-sans,size:10.5pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:9pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:n=>[(#chapter-num(n))],number-align:right)
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric","china-national-standard-gb-t-7714-2025-numeric","chinese-gb7714-2005-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  let first=true
  for x in parts{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{
      if not first{pagebreak(weak:true)}
      first=false
      reset()
    }
    x
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:size,leading:size*.5,entry-spacing:size*.5)
  }
  if has("notes"){end([注释]);s("notes")}
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("A",n.first())]}else{numbering("A.1",..n)}})
    let app-num(n)=numbering("A-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:n=>[(#app-num(n))])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 A],numbering:none,outlined:true)}
    let first=true
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{
        if not first{pagebreak(weak:true)}
        first=false
        reset()
      }
      x
    }
  }
  if not meta.is_blind and has("acknowledgements"){end([致　谢]);s("acknowledgements")}
  if complete and work{page(..paper,header:none,footer:none,numbering:none,[])}
}
