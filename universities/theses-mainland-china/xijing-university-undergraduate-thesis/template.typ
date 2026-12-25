#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[])
  let candidate=if meta.is_blind{""}else{meta.authors.map(a=>a.name).first(default:"")}
  let kind=if g("kind")=="design"{"毕业设计"}else{"毕业论文"}
  let paper=(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:30mm,right:22mm))
  let seq(c)=if c.has("children"){c.children}else{(c,)}
  let body=seq(slots.body)
  let heads=body.any(x=>x!=none and x.func()==heading)
  let work=body.any(x=>x!=none and (x.func() in (heading,figure,math.equation,list,enum) or (x.func()==text and x.text.match(regex("\\S"))!=none)))
  let centered(t,size:16pt,font:zh-sans,bold:false)=align(center,block(width:100%,{
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:0pt)
    text(t,font:font,size:size,weight:if bold{"bold"}else{"regular"})
  }))
  let continued=(page,last)=>if page>0{context{
    let f=query(selector(figure.where(kind:table)).before(here())).last(default:none)
    if f!=none{
      centered([#f.supplement #numbering(f.numbering,..f.counter.at(f.location()))（续）],size:10.5pt,font:zh-serif)
      v(5pt)
    }
  }}
  show:oni-academic-defaults.with(continued:continued)
  let full-width(c)={
    if c.func()==table{
      let fs=c.fields()
      let kids=fs.remove("children")
      let cols=fs.remove("columns")
      let widths=cols.map(v=>if v==auto{1fr}else{v})
      table(columns:widths,..fs,..kids)
    }else if c.has("children"){c.children.map(full-width).join()}else{c}
  }
  show:oni-figures.with(layout:p=>{
    p.words
    if p.above{
      block(sticky:true,above:7pt,below:6pt,p.captions)
      full-width(p.body)
    }else{
      p.body
      block(above:6pt,below:7pt,p.captions)
    }
    if p.note!=none{block(above:4pt,align(left,text(p.note,size:10.5pt)))}
    p.footnotes
  })
  set document(title:meta.title,author:if candidate==""{()}else{(candidate,)})
  set text(font:zh-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),justify:true,leading:10pt,spacing:10pt)
  page(..paper,header:none,footer:none,numbering:none,{
    set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:0pt)
    v(20mm)
    align(center,image("wordmark.png",width:102pt,alt:"西京学院"))
    v(6mm)
    centered([#(if g("cohort")!=""{str(g("cohort"))+" 届"}else{""})本科#kind],size:28pt,bold:true)
    v(11mm)
    align(center,image("logo.png",width:99pt,alt:"西京学院校徽"))
    v(39mm)
    set text(font:zh-fangsong,size:16pt)
    let under(t,font:zh-fangsong,bold:true)=block(width:100%,stroke:(bottom:.5pt),inset:(bottom:4pt),centered(t,size:16pt,font:font,bold:bold))
    grid(columns:(30mm,1fr),row-gutter:10pt,align:left+top,
      [题目：],under({meta.title;if g("subtitle")!=""{linebreak();text([——#g("subtitle")],font:zh-fangsong)}},font:zh-sans,bold:false),
      ..if not meta.is_blind{(
        [学院：],under(g("department")),
        [专业：],under(g("major")),
        [学号：],under(g("student_id")),
        [姓名：],under(candidate),
        [导师：],under(g("supervisor")),
      )}else{()})
    v(1fr)
    centered(g("date"),size:16pt,font:zh-serif)
    v(3pt)
    centered([教务处制],size:12pt,font:zh-serif)
  })
  if not meta.is_blind and (work or has("declaration")){
    page(..paper,header:{centered([声 明],size:10.5pt,font:zh-serif);v(2pt);line(length:100%,stroke:.5pt)},footer:none,numbering:none,{
      centered([西京学院原创性声明],size:16pt)
      v(18pt)
      if has("declaration"){s("declaration")}else{
        [本人郑重声明：]
        parbreak()
        [本人所呈交的#kind，是在导师的指导下独立进行研究所取得的成果。#kind 中凡引用他人已经发表或未发表的成果、数据、观点等，均已明确注明出处。除文中已经注明引用的内容外，不包含任何其他个人或集体已经发表或在网上发表的论文。]
        parbreak()
        [特此声明。]
      }
      v(22pt)
      [论文作者签名：]
      v(22pt)
      [指导教师签名：]
      v(22pt)
      [日期：]
    })
  }
  let running(t)={centered(t,size:10.5pt,font:zh-serif);v(2pt);line(length:100%,stroke:.5pt)}
  let folio(fmt)=context centered(numbering(fmt,counter(page).get().first()),size:10.5pt,font:zh-serif)
  let sect(t,font:zh-sans,listed:false)={
    show heading:it=>block(sticky:true,above:22pt,below:22pt,centered(it.body,size:16pt,font:font))
    heading(t,numbering:none,outlined:listed)
  }
  if has("abstract") or has("abstract-en") or heads{
    counter(page).update(1)
    if has("abstract"){
      set page(..paper,header:running([摘 要]),footer:folio("I"),numbering:"I")
      sect([摘 要])
      s("abstract")
      if meta.keywords_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);strong([关键词：]);meta.keywords_list.join("；")})}
      pagebreak(weak:true)
    }
    if has("abstract-en"){
      set page(..paper,header:running([ABSTRACT]),footer:folio("I"),numbering:"I")
      set text(font:latin-serif,lang:"en",size:12pt)
      sect([ABSTRACT],font:latin-serif)
      s("abstract-en")
      if meta.keywords_en_list.len()>0{v(12pt);block({set par(first-line-indent:0pt);strong([Keywords: ]);meta.keywords_en_list.join("; ")})}
      pagebreak(weak:true)
    }
    if heads{
      set page(..paper,header:running([目 录]),footer:folio("I"),numbering:"I")
      sect([目 录])
      show outline.entry:set text(font:zh-serif,size:12pt)
      show outline.entry:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
      outline(title:none,depth:3,indent:1em)
      pagebreak(weak:true)
    }
  }
  set page(..paper,header:if work{running([西京学院本科#kind])}else{none},footer:if work{folio("1")}else{none},numbering:if work{"1"}else{none})
  if work{counter(page).update(1);counter(footnote).update(0)}
  set heading(numbering:"1.1")
  show heading:set text(font:zh-sans,size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:0pt)
  show heading:set block(above:10pt,below:10pt,sticky:true)
  show heading.where(level:1):set text(size:16pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set block(above:22pt,below:22pt,sticky:true)
  show heading.where(level:2):set text(size:14pt)
  let n(n)=[#counter(heading).get().first()-#n]
  show figure.where(kind:image):set figure(supplement:[图],numbering:n,gap:6pt)
  show figure.where(kind:table):set figure(supplement:[表],numbering:n,gap:6pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:0pt,justify:false)
  show figure.caption:set align(center)
  show figure.where(kind:table):set figure.caption(position:top)
  show table:set text(font:zh-serif,size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
  set math.equation(supplement:[式],numbering:x=>[（#n(x)）],number-align:right)
  let numeric=g("style") in (none,"","china-national-standard-gb-t-7714-2015-numeric")
  show link:it=>{
    show regex("\\[[0-9, –-]+\\]"):x=>if numeric{super(x)}else{x}
    it
  }
  let reset()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    counter(math.equation).update(0)
  }
  for x in body{
    if x==none{continue}
    if x.func()==heading and x.at("depth",default:1)==1{reset()}
    x
  }
  let end(t)={pagebreak(weak:true);heading(t,numbering:none,outlined:true)}
  if not meta.is_blind and has("acknowledgements"){end([致 谢]);s("acknowledgements")}
  if has("bibliography"){
    end([参考文献])
    render-bib(slots.bibliography,size:12pt,leading:10pt,entry-spacing:10pt)
  }
  if has("appendix"){
    pagebreak(weak:true)
    counter(heading).update(0)
    set heading(numbering:(..ns)=>{let n=ns.pos();if n.len()==1{[附录 #numbering("I",n.first())]}else{numbering("I.1",..n)}})
    let app-num(n)=numbering("I-1",calc.max(1,counter(heading).get().first()),n)
    show figure.where(kind:image):set figure(numbering:app-num)
    show figure.where(kind:table):set figure(numbering:app-num)
    set math.equation(numbering:x=>[（#app-num(x)）])
    let children=seq(s("appendix"))
    if not children.any(x=>x!=none and x.func()==heading and x.at("depth",default:1)==1){heading([附录 I],numbering:none,outlined:true)}
    for x in children{
      if x!=none and x.func()==heading and x.at("depth",default:1)==1{reset()}
      x
    }
  }
}
