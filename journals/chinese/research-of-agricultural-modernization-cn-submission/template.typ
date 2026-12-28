#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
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
 let named=not meta.is_blind
 let au=if named {meta.authors}else{()}
 let get(o,k)={let x=o.at(k,default:"");if x==none {""}else{x}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=au.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(u)=units.position(n=>n==u)+1
 let en(u)={let r=rec.find(r=>r.name==u and has(get(r,"name_en")));if r==none {""}else{r.name_en}}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let middle(x,above:0pt,below:0pt)=block(width:100%,sticky:false,above:above,below:below,align(center,x))
 let cors=au.filter(a=>a.at("corresponding",default:false)==true)
 let co=if named and has(val("corresponding_author")) {au.find(a=>a.name==val("corresponding_author"))}else if cors.len()==1 {cors.first()}else{none}
 let byline(eng:false)={
  let key=if eng {"name_en"}else{"name"}
  let authors=au.filter(a=>has(get(a,key)))
  let known=authors.map(own).flatten().dedup()
  if authors.len()>0 {
   let names=authors.map(a=>{
    let ids=own(a).filter(u=>not eng or has(en(u))).map(u=>str(no(u))).join(",")
    [#get(a,key)#if ids!="" or a==co {super(size:.65em,typographic:false,[#ids#if a==co {[\*]}])}]
   })
   middle(tx(10.5pt,names.join(if eng {", "}else{"，"}),font:if eng {latin-serif}else{zh-serif}),below:2.5pt)
   let rr=units.filter(u=>u in known and (not eng or has(en(u)))).map(u=>[#(str(no(u)) + ". ")#if eng {en(u)}else{u}])
   if rr.len()>0 {
    middle(tx(9pt,if eng {[(#rr.join("; "))]}else{[（#rr.join("；")）]},font:if eng {latin-serif}else{zh-serif}),below:2.4pt)
   }
  }
 }
 let item(k,v,eng:false,after:0pt)=if has(v) {
  set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
  block(width:100%,above:0pt,below:after,breakable:true,tx(9pt,[#text(font:if eng {latin-serif}else{zh-strong},weight:"bold",k)#v],font:if eng {latin-serif}else{zh-fangsong}))
 }
 let private=()
 if named and (has(val("fund")) or has(val("fund_en"))) {
  private.push([#if has(val("fund")) {[基金项目：#val("fund")]}#if has(val("fund_en")) {[ Supported by #val("fund_en")]}])
 }
 if co!=none and has(get(co,"email")) {private.push([\*通信作者 Corresponding author (#get(co,"email"))])}
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:54pt,top:78pt,bottom:54pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:9pt,spacing:9pt)
 set heading(numbering:"1.1.1")
 show heading:it=>context {
  let d=it.at("depth",default:1)
  let htext=tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(.55em)}#it.body],font:if d < 3 {zh-sans}else{zh-fangsong})
  if d == 3 {htext;h(.5em)}else{
   block(sticky:true,above:if d==1 {9.75pt}else{0pt},below:if d==1 {9.75pt}else{0pt},{
    set par(first-line-indent:0pt)
    htext
   })
  }
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,align:center,inset:(x:3pt,y:2pt))
 show table:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  if t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {t}
  else {table(columns:t.columns,align:center,stroke:none,table.hline(y:0,stroke:1pt),table.hline(y:1,stroke:.5pt),..t.children,table.hline(stroke:1pt))}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f => {
   if f.caption != none { block(width:100%,sticky:true,below:f.gap,align(center,f.caption)) }
   set align(center)
   show block:set block(breakable:true)
   f.body
 }
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.6em))
 show figure.caption:set text(font:zh-sans,weight:"bold",size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 {
  set par(first-line-indent:0pt)
  middle(tx(16pt,[#meta.title#if private.len()>0 {
   footnote(numbering:_=>[],private.join(parbreak()))
   counter(footnote).update(0)
  }],font:zh-sans),below:4pt)
  byline()
  item([摘要：],slots.at("abstract",default:none))
  if meta.keywords_list.len()>0 {item([关键词：],meta.keywords_list.join("；"))}
  if has(val("clc")) or has(val("document_code")) {
   item([],[
    #if has(val("clc")) {[中图分类号：#val("clc")]}#if has(val("clc")) and has(val("document_code")) {h(2em)}#if has(val("document_code")) {[文献标识码：#val("document_code")]}
   ])
  }
  if has(val("title_en")) {middle(tx(10.5pt,val("title_en"),font:latin-serif,weight:"bold"),above:1pt,below:2.5pt)}
  byline(eng:true)
  item([Abstract: ],slots.at("abstract-en",default:none),eng:true)
  if meta.keywords_en_list.len()>0 {item([Keywords: ],meta.keywords_en_list.join("; "),eng:true,after:14pt)}
 }
 {
  oni-run-in-headings(slots.body, levels:(3,))
  if named and has(slots.at("acknowledgements",default:none)) {slots.acknowledgements}
  if (slots.bibliography not in (none,[])) {
   block(sticky:true,above:8pt,below:5.1pt,tx(10.5pt,[参考文献：],font:zh-sans))
   set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
   render-bib(slots.at("bib_manual", default: none), leading: 6.6pt, entry-spacing: 6.6pt, hanging-indent: 18pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6.6pt,entry-spacing:6.6pt,hanging-indent:18pt)}
  }
  if "appendix" in slots {render-appendix(oni-run-in-headings(slots.appendix, levels:(3,)))}
 }
}
