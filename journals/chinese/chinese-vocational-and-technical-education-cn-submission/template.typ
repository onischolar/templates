#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show:oni-academic-defaults
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,[],(),"")
  let pitch=17.4pt
  let lead=6.4pt
  let wid=470pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(width:212mm,height:285mm,margin:(left:65.5pt,right:65.4pt,top:64pt,bottom:48pt),
    columns:2,header:{
      align(center,text(font:zh-serif,size:13pt)[中国职业技术教育])
      v(1pt)
      align(center,text(font:latin-serif,size:6.5pt)[Chinese Vocational and Technical Education])
      v(2pt)
      line(length:100%,stroke:.4pt)
    },header-ascent:5pt,
    footer:context align(if calc.rem(counter(page).get().first(),2)==1{right}else{left},
      text(size:9pt)[— #counter(page).display() —]),numbering:none)
  set columns(gutter:21pt)
  set text(font:zh-serif,size:11pt,lang:"zh",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:lead,spacing:lead,justify:true)
  let row(c,sz:11pt,p:pitch,face:zh-serif,weight:"regular",pos:left,above:0pt,below:0pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:sz,weight:weight,top-edge:sz,bottom-edge:0pt)
      let ld=calc.max(2pt,p - sz)
      set par(first-line-indent:0pt,leading:ld,spacing:ld,justify:pos==left)
      align(pos,c)
    })
  }
  let names(en:false)=authors.filter(a=>not en or has(a.at("name_en",default:"")))
    .map(a=>if en{a.name_en}else{a.name}).join(if en{", "}else{"，"})
  let records=authors.map(a=>a.affiliation_list).flatten()
  let units=records.map(u=>u.name).filter(has).dedup()
  let meta-row(label,c)=if has(c){row([#text(font:zh-strong,weight:"bold",label)#c],sz:10pt,p:14.4pt,face:zh-kai)}
  let front=block(width:100%,{
    v(26pt)
    row(meta.title,sz:21pt,p:32pt,face:zh-strong,weight:"bold",pos:center,below:9pt,sticky:true)
    if has(g("subtitle")){row(g("subtitle"),sz:18pt,p:25pt,face:zh-strong,weight:"bold",pos:center,below:8pt,sticky:true)}
    if authors.len()>0{row(names(),sz:14pt,p:20pt,face:zh-kai,pos:center,below:13pt)}
    block(width:100%,inset:(x:20pt),{
      meta-row([［摘　要］],s("abstract"))
      if meta.keywords_list.len()>0{meta-row([［关键词］],meta.keywords_list.join("；"))}
      if named and (has(g("author_bio")) or units.len()>0){
        meta-row([［作者简介］],if has(g("author_bio")){g("author_bio")}else{units.join("；")})
      }
      let codes=(
        if has(g("classification")){[中图分类号：#g("classification")]},
        if has(g("document_code")){[文献标识码：#g("document_code")]},
        if has(g("article_number")){[文章编号：#g("article_number")]}
      ).filter(has)
      if codes.len()>0{row(codes.join([　]),sz:10.5pt,face:zh-strong)}
    })
  })
  place(top,scope:"parent",float:true,clearance:18pt,front)
  // 投稿须知要求基金放第一页下方，优先于刊印版作者简介旁的位置。
  if named and has(g("funding")){
    place(bottom,scope:"parent",float:true,clearance:8pt,block(width:100%,{
      line(length:42%,stroke:.4pt)
      meta-row([［基金项目］],g("funding"))
    }))
  }
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{[#n.last(). ]}
    else{[(#n.last())]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:11pt,weight:"regular")
  show heading.where(level:1):set text(font:zh-strong,weight:"bold")
  show heading.where(level:2):set text(font:zh-kai,weight:"regular")
  show heading:set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  show heading:set block(above:5pt,below:5pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure.where(kind:table):set figure(gap:5.5pt)
  show figure:set block(above:pitch,below:pitch)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-strong,size:9pt,weight:"bold")
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  // 2026年第17期的实表是横线全分隔、内列竖线而左右开口。
  set table(align:left+top,inset:(x:2.5pt,y:2pt),
    stroke:(x,y)=>(top:.4pt,bottom:.4pt,left:if x>0{.4pt}else{none},right:none))
  show table:set text(font:zh-serif,size:8pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)",number-align:right,supplement:[式])
  set footnote(numbering:"1")
  set footnote.entry(clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")],above:5pt)}
  if has(s("bibliography")){
    row([参考文献：],sz:9pt,p:14.4pt,face:zh-strong,weight:"bold",above:7pt,below:5pt,sticky:true)
    if has(g("reference_entries")) and slots.bib_entries.len()>0{
      let manual=slots.at("bib_manual",default:none)
      if has(manual){render-bib(manual,size:8pt,leading:6.4pt)}
      let edits=g("reference_entries").split("\n").map(x=>x.split("｜")).filter(x=>x.len()==2 and has(x.last()))
      set text(size:8pt)
      set par(first-line-indent:0pt,leading:6.4pt,spacing:6.4pt)
      for e in slots.bib_entries{
        let edit=edits.find(x=>x.first()==e.key)
        let content=if edit==none{e.body}else{text(edit.last())}
        [#block(width:100%,grid(columns:(17pt,1fr),align:left+top,
          if e.label==none{str(e.index)}else{e.label},content))#if e.target!=none{label(e.target)}]
      }
    }else{render-bib(s("bibliography"),size:8pt,leading:6.4pt,hanging-indent:16pt)}
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
    // 英文摘要通栏顺序置于书目后，可自然续页。
    set page(columns:1)
    {
      if has(g("title_en")){row(g("title_en"),sz:11pt,p:18pt,face:latin-serif,weight:"bold",pos:center,below:6pt,sticky:true)}
      if authors.len()>0 and has(names(en:true)){row(names(en:true),sz:11pt,p:16pt,face:latin-serif,weight:"bold",pos:center,below:5pt)}
      if has(s("abstract-en")){row([#strong[［Abstract］] #s("abstract-en")],sz:11pt,p:18pt,face:latin-serif)}
      if meta.keywords_en_list.len()>0{
        row([#strong[［Keywords］] #meta.keywords_en_list.join("; ")],sz:11pt,p:18pt,face:latin-serif)
      }
    }
  }
}
