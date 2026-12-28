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
  show: oni-academic-defaults
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let g(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let units=au.map(a=>a.affiliation_list).flatten().map(u=>u.name).filter(has).dedup()
  let names=au.map(a=>{
    let nums=a.affiliation_list.map(u=>u.name).filter(u=>u in units).dedup()
      .map(u=>str(units.position(x=>x==u)+1))
    [#a.name#if units.len()>1 and nums.len()>0{super(nums.join("，"))}]
  }).join("，")
  let row(c,size:12pt,pitch:18pt,font:zh-serif,weight:"regular",where:left,
    above:0pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:font,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      let ld=calc.max(2pt,pitch - size)
      set par(first-line-indent:indent,leading:ld,spacing:ld,justify:where==left)
      align(where,c)
    })
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:center)
  set text(font:zh-serif,lang:"zh",size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:24pt,all:true),leading:6pt,spacing:6pt,justify:true)
  row([#meta.title#if named and has(g("funding")){super("*")}],
    size:18pt,pitch:26pt,font:zh-strong,weight:"bold",where:center,below:12pt,sticky:true)
  row(names,where:center,sticky:true)
  if units.len()>0{
    row([( #units.enumerate().map(((i,u))=>[#if units.len()>1{[#(i+1). ]}#u]).join("；") )],
      size:10.5pt,pitch:16pt,where:center,below:12pt,sticky:true)
  }
  if named and has(g("funding")){
    place(bottom,float:true,clearance:12pt,{
      line(length:33%,stroke:.5pt)
      row([\* #g("funding")],size:10.5pt,pitch:16pt)
    })
  }
  if has(s("abstract")){row([#strong[【摘要】]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[【关键词】]#meta.keywords_list.join("　")],below:12pt)}
  let en=g("title_en")
  if has(en){row(en,font:latin-serif,weight:"bold",where:center,sticky:true)}
  if has(s("abstract-en")){row([#strong[Abstract: ]#s("abstract-en")],font:latin-serif)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[#numbering("一",n.last())、]}
    else if n.len()==2{[（#numbering("一",n.last())）]}
    else if n.len()==3{[#n.last(). ]}
    else{[(#n.last())]}
  }
  set heading(numbering:hnum)
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  show heading:set block(sticky:true,above:6pt,below:6pt)
  set math.equation(numbering:"(1)",number-align:end)
  let circle(n)=if n<=20{str.from-unicode(0x2460+n - 1)}else{str(n)}
  set footnote(numbering:circle)
  set footnote.entry(separator:line(length:33%,stroke:.4pt),clearance:12pt,gap:6pt)
  show footnote.entry:set text(font:zh-serif,size:10.5pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  show figure.where(kind:image):set figure(supplement:[图])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:6pt,below:6pt)
  set figure(gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(font:zh-serif,size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  set table(align:left+top,inset:(x:3pt,y:3pt))
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
  s("body")
  if has(s("appendix")){render-appendix(s("appendix"))}
  if named and has(s("acknowledgements")){row([致谢：#s("acknowledgements")])}
  if has(s("notes")){
    row([注释：],weight:"bold",size:10.5pt,pitch:16pt,sticky:true)
    row(s("notes"),size:10.5pt,pitch:16pt)
  }
  if has(s("bibliography")){
    row([参考文献：],size:10.5pt,pitch:16pt,weight:"bold",sticky:true)
    render-bib(s("bibliography"),size:10.5pt,leading:5.5pt)
  }
  if named and has(g("contact")){
    row([作者联系方式：#g("contact")],size:10.5pt,pitch:16pt,above:10pt)
  }
}
