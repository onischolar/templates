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
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      block(above: step, below: step, it)
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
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
 let lineup(x,above:0pt,below:0pt)=block(width:100%,sticky:false,above:above,below:below,align(left,x))
 let byline(eng:false)={
  let key=if eng {"name_en"}else{"name"}
  let authors=au.filter(a=>has(get(a,key)))
  let known=authors.map(own).flatten().dedup()
  if authors.len()>0 {
   let names=authors.map(a=>{
    let ids=own(a).filter(u=>not eng or has(en(u))).map(u=>str(no(u))).join(",")
    [#get(a,key)#if ids!="" {super(size:.65em,typographic:false,ids)}]
   })
   lineup(tx(10.5pt,names.join(if eng {", "}else{"　"}),font:if eng {latin-serif}else{zh-serif}),below:4.5pt)
   let rr=units.filter(u=>u in known and (not eng or has(en(u)))).map(u=>[#super(size:.65em,typographic:false,str(no(u)))#h(.3em)#if eng {en(u)}else{u}])
   if rr.len()>0 {
    lineup(tx(10.5pt,rr.join(if eng {"; "}else{"；"}),font:if eng {latin-serif}else{zh-serif}),below:4.5pt)
   }
  }
 }
 let item(k,v,eng:false,after:0pt)=if has(v) {
  set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
  block(width:100%,above:0pt,below:after,breakable:true,tx(10.5pt,[#if has(k) {text(weight:"bold",k);h(.3em)}#v],font:if eng {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:24pt,all:true),leading:5.25pt,spacing:5.25pt)
 set heading(numbering:(..v)=>{let n=v.pos();if n.len()==1 {numbering("一、",n.last())}else if n.len()==2 {numbering("（一）",n.last())}else if n.len()==3 {numbering("1.",n.last())}else{numbering("(1)",n.last())}})
 show heading:it=>context {
  let d=it.at("depth",default:1)
  block(sticky:true,above:if d==1 {8pt}else{5.25pt},below:5.25pt,{
   set par(first-line-indent:0pt)
   tx(if d==1 {14pt}else{12pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(.5em)}#it.body],weight:if d <= 2 {"bold"}else{"regular"})
  })
 }
 set footnote(numbering:"①")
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
  else {table(columns:t.columns,align:center,stroke:(_,y)=>(top:if y==0{1pt},bottom:if y==0{.5pt}),..t.children,table.hline(stroke:1pt))}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):f=>context {
   if f.placement==none and measure(f.body,width:300pt).height>210pt{
     block(width:100%,breakable:true,{
       if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
       {show block:set block(breakable:true);f.body}
     })
   }else{f}
 }
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.6em))
 show figure.caption:set text(font:zh-sans,weight:"bold",size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 {
  set par(first-line-indent:0pt)
  block(width:100%,below:10pt,align(center,tx(18pt,meta.title,font:zh-sans,weight:"bold")))
  byline()
  item([摘　要：],slots.at("abstract",default:none),after:4pt)
  if meta.keywords_list.len()>0 {item([关键词：],meta.keywords_list.join("；"),after:6pt)}
  if has(val("title_en")) {block(width:100%,above:6pt,below:6pt,align(center,tx(14pt,val("title_en"),font:latin-serif,weight:"bold")))}
  byline(eng:true)
  item([Abstract:],slots.at("abstract-en",default:none),eng:true,after:4pt)
  if meta.keywords_en_list.len()>0 {item([Keywords:],meta.keywords_en_list.join("; "),eng:true,after:8pt)}
 }
 v(8pt)
 {
  slots.body
  if named and has(slots.at("acknowledgements",default:none)) {item([致谢：],slots.acknowledgements)}
  if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
   block(sticky:true,above:10.5pt,below:5.25pt,tx(10.5pt,[参考文献],weight:"bold"))
   set text(font:latin-serif+zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
   ({render-bib(slots.at("bib_manual", default: none), leading:5.25pt, entry-spacing:5.25pt, hanging-indent:17pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.25pt,entry-spacing:5.25pt,hanging-indent:17pt)}})
  }
  if "appendix" in slots {render-appendix(slots.appendix)}
  if named {
   item([基金项目：],val("fund"))
   item([作者简介：],val("author_bio"))
   item([联系方式：],val("author_contact"))
  }
 }
}
