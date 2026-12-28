#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:)) = {
  let meta = {
    let out = meta
    if meta.is_blind {
      for (key, safe) in (("ethics","anonymous_ethics"),) { out.insert(key, meta.at(safe, default: "")) }
    }
    out
  }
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
  show: oni-academic-defaults
  show: oni-caption-en-above
  let g(key)=meta.at(key,default:"")
  let s(key)=slots.at(key,default:[])
  let has(value)=value not in (none,"",[],[ ])
  let authors=if meta.is_blind {()}else{meta.authors}
  let units=authors.map(a=>a.affiliation_list).flatten().map(x=>x.name).filter(has).dedup()
  let person(a)={
    let ix=a.affiliation_list.map(x=>x.name).filter(x=>x in units).dedup().map(x=>str(units.position(y=>y==x)+1))
    [#a.name#if ix.len()>0 {super(ix.join(","))}#if a.at("corresponding",default:false) {super("*")}]
  }
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(left:25mm,right:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  let title-row()=block(width:100%,above:0pt,below:14pt,{
    set text(font:zh-serif,size:16pt,weight:"bold")
    set par(first-line-indent:0pt,leading:8pt,justify:false)
    align(center,meta.title)
  })
  if not meta.is_blind and (authors.len()>0 or has(g("funding")) or has(g("correspondence")) or has(g("correspondence_en"))) {
    title-row()
    block(width:100%,{
      set text(size:16pt,weight:"bold")
      set par(first-line-indent:0pt,leading:8pt,spacing:8pt,justify:false)
      if authors.len()>0 {align(center,authors.map(person).join("，"))}
      for (i,unit) in units.enumerate() {[(#(i+1)) #unit];parbreak()}
      if has(g("funding")) {[基金项目：#g("funding")];parbreak()}
      if has(g("correspondence")) {[通信作者：#g("correspondence")];parbreak()}
      for a in authors.filter(a=>has(a.at("name_en",default:none))) {
        text(font:latin-serif,a.name_en)
        [ ]
      }
      if has(g("correspondence_en")) {parbreak();text(font:latin-serif,[Correspondence: #g("correspondence_en")])}
    })
    pagebreak()
  }
  title-row()
  let summary(label,value)=block(width:100%,below:4pt,{
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    [#strong(label)#value]
  })
  if has(s("abstract")) {summary("【摘 要】 ",s("abstract"))}
  if meta.keywords_list.len()>0 {summary("【关键词】 ",meta.keywords_list.join("；"))}
  if has(g("clc")) or has(g("document_code")) {
    summary("",[#if has(g("clc")) {strong[【中图分类号】] + g("clc")} #if has(g("document_code")) {strong[【文献标识码】] + g("document_code")}])
  }
  if has(g("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0 {
    block(width:100%,above:8pt,below:8pt,{
      set text(font:latin-serif,lang:"en")
      if has(g("title_en")) {summary("",strong(g("title_en")))}
      if has(s("abstract-en")) {summary("【Abstract】 ",s("abstract-en"))}
      if meta.keywords_en_list.len()>0 {summary("【Key words】 ",meta.keywords_en_list.join("; "))}
    })
  }
  set heading(numbering:"1.1",supplement:[节])
  show heading:set block(sticky:true,above:8pt,below:7pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  set math.equation(numbering:"(1)",supplement:[式])
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(0.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt)
  show figure.caption:it=>block(width:100%,sticky:it.position==top,align(center,it))
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set align(left+top)
  show table:set text(size:10.5pt)
  show table:set par(first-line-indent:0pt,leading:5.5pt,justify:false)
  show footnote.entry:set text(size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt)
  s("body")
  if has(g("ethics")) {heading(numbering:none)[伦理声明];g("ethics")}
  if not meta.is_blind {
    if has(g("conflict")) {heading(numbering:none)[利益冲突];g("conflict")}
    if has(g("contribution")) {heading(numbering:none)[作者贡献];g("contribution")}
    if has(s("acknowledgements")) {heading(numbering:none)[致谢];s("acknowledgements")}
  }
  if has(s("bibliography")) or has(s("bib_manual")) {
    heading(numbering:none)[参考文献]
    render-bib(s("bibliography"),size:10.5pt,leading:5.5pt,hanging-indent:16pt)
  }
  if has(s("appendix")) {render-appendix(s("appendix"))}
}
