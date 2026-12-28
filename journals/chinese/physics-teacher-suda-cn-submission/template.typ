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
 let a=if meta.is_blind {()}else{meta.authors}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let fs(body,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,body)
 let pane(c,centered:false,above:0pt,below:0pt,sticky:false)=block(width:100%,breakable:true,sticky:sticky,above:above,below:below,if centered{align(center,c)}else{c})
 let units=a.map(u=>u.at("affiliation_list",default:())).flatten()
 let keys=units.map(u=>get(u,"name")).filter(has).dedup()
 let idx(u,english:false)=u.at("affiliation_list",default:()).map(q=>get(q,"name")).filter(k=>k in keys and (not english or units.any(q=>q.name==k and has(get(q,"name_en"))))).dedup().map(k=>keys.position(x=>x==k)+1)
 let nmark(u,english:false)={
  let seq=idx(u,english:english)
  if keys.len()>1 and seq.len()>0 {super(seq.map(str).join(","))}
 }
 let cn=a.map(u=>[#u.name#nmark(u)]).join("，")
 let en=a.filter(u=>has(get(u,"name_en"))).map(u=>[#u.name_en#nmark(u,english:true)]).join(", ")
 let affiliations(eng:false)=keys.enumerate().map(((i,k))=>{
   let txt=if eng {units.filter(u=>u.name==k).map(u=>get(u,"name_en")).filter(has).at(0,default:none)}else{k}
   if has(txt) {if keys.len()>1 {[#(i+1). #txt]}else{txt}}
 }).filter(has).join(if eng {"; "}else{"；"})
 let some(k,label)=if has(val(k)){[#label#val(k)]}
 show:oni-academic-defaults
 set document(title:meta.title,author:a.map(u=>u.name))
 set page(paper:"a4",margin:(left:66.64pt,right:66.64pt,top:25mm,bottom:25mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),justify:true,leading:5.25pt,spacing:5.25pt)
 show text: s=>if s.text.contains("。") {text(s.text.replace("。","."))}else{s}
 set heading(numbering:"1．1．1")
 show heading:h0=>context {
  let d=h0.at("depth",default:1)
  if d==1 and h0.body==[引言] and counter(heading).get()==(1,) {counter(heading).update(0)} else {pane(fs([#if h0.numbering!=none {counter(heading).display(h0.numbering);h(1em)}#h0.body],s:10.5pt,f:zh-sans,w:"bold"),above:5.25pt,below:5.25pt,sticky:true)}
 }
 set table(stroke:none,inset:(x:3.5pt,y:2.5pt))
 show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt)
 show table:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show table:t=>{
  let head=t.children.at(0,default:none)
  if head!=none and head.func()==table.header and not t.children.any(k=>k.func()==table.hline or k.func()==table.vline) {
   table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.75pt),..head.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:table):f=>{
  if f.placement==none{block(width:100%,breakable:true,{if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)};show block:set block(breakable:true);f.body})}else{f}
 }

 set figure.caption(separator:h(1em))
 show figure.caption:set align(center)
 show figure.caption:set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
 show figure.caption:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
 show figure.caption.where(kind:table):set text(font:zh-sans,weight:"bold")
 show figure.caption.where(position:top):set block(sticky:true)
  set math.equation(numbering:"(1)")
 let row(label,b,indent:false,sticky:false)=if has(b) {pane([#if indent {h(2em)}#label#b],below:3pt,sticky:sticky)}
 {
  set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  pane(fs(meta.title,s:16pt,w:"bold"),centered:true,below:5pt,sticky:true)
  if has(cn) {pane(fs(cn,s:10.5pt),centered:true,below:3pt)}
  if has(affiliations()) {pane(fs([（#affiliations()）],s:10.5pt),centered:true,below:5pt)}
  row([摘要：],slots.at("abstract",default:none),indent:true)
  if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),indent:true)}
 }

 v(4pt)
 slots.body
 if "acknowledgements" in slots and not meta.is_blind {pane(strong[致谢],above:8pt,below:3pt,sticky:true);slots.acknowledgements}
 if "appendix" in slots {render-appendix(slots.appendix)}
 if slots.at("bibliography",default:none) not in (none,[]) {
  set text(font:zh-serif,size:10.5pt,top-edge:10.5pt)
  set par(first-line-indent:0pt,leading:5.25pt,spacing:5.25pt)
  pane(fs([参考文献],s:10.5pt,f:zh-sans,w:"bold"),above:8pt,below:4pt,sticky:true)
  { {set par(first-line-indent:0pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}}
 }
 {
  set par(first-line-indent:0pt,justify:false,leading:5.25pt,spacing:5.25pt)
  let ae=slots.at("abstract-en",default:none)
  let et=val("title_en")
  if has(et) or has(ae) or meta.keywords_en_list.len()>0 {
   set text(font:latin-serif,lang:"en")
   if has(et) {pane(fs(et,s:14pt,f:latin-serif,w:"bold"),centered:true,above:8pt,below:4pt,sticky:true)}
   if has(en) {pane(en,centered:true,below:3pt)}
   if has(affiliations(eng:true)) {pane([(#affiliations(eng:true))],centered:true,below:4pt)}
   row([Abstract: ],ae)
   if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "))}
  }
  if not meta.is_blind {
   let lines=(([基金项目：],"funding"),([通讯地址：],"postal_address"),([联系电话：],"phone"),([电子信箱：],"contact_email")).filter(((k,f))=>has(val(f)))
   for (i,(k,f)) in lines.enumerate() {row(k,val(f),sticky:i < lines.len() - 1)}
  }
 }
}
