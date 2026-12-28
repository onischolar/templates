#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
 let en(u)={let s=rec.find(r=>r.name==u and has(get(r,"name_en")));if s==none {""}else{s.name_en}}
 let flagged=au.filter(a=>a.at("corresponding",default:false)==true)
 let selected=(val("corresponding_author_1"),val("corresponding_author_2")).filter(has).dedup()
 let cors=if selected.len()>0 {selected.map(n=>au.find(a=>a.name==n)).filter(a=>a!=none)}else if flagged.len()<=2 {flagged}else{()}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:false,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-serif}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 {ids.join(",")}else{""})+(if a in cors {"△"}else{""})
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(11pt,names.join(if english {", "}else{[　]}),font:f),below:4pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {super(size:.65em,typographic:false,str(no(u)));h(.25em)}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9.5pt,if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:f),below:7pt)}
   }
 }
 let vocab(english:false)=if english {(("objective_en",[Objective]),("methods_en",[Methods]),("results_en",[Results]),("conclusion_en",[Conclusion]))}else{(("objective_cn",[目的]),("methods_cn",[方法]),("results_cn",[结果]),("conclusion_cn",[结论]))}
 let summary-text(english:false)={
  let old=slots.at(if english {"abstract-en"}else{"abstract"},default:none)
  if has(old) {old}else{
    vocab(english:english).filter(m=>has(val(m.first()))).map(m=>[#strong(m.last())#(if english {[: ]}else{[　]})#val(m.first())]).join(if english {[ ]}else{[　]})
  }
 }
 let row(k,v,english:false,size:10.5pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:15pt - size,spacing:15pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(x:25mm,y:25mm),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt)
 set heading(numbering:(..nn)=>{
   let n=nn.pos()
   if n.len()==1 {numbering("1.",n.last())}
   else {[（#numbering("1.1.1",..n.slice(1))）]}
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   let intro=d==1 and repr(it.body) in ("[引言]","[前言]") and counter(heading).get().first()==1
   if intro {counter(heading).update(0)}
   else {block(sticky:true,above:if d==1 {9pt}else{5pt},below:4.5pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(.5em)}#it.body],font:if d<=2 {zh-sans}else{zh-serif}))}
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:latin-sans,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table):set block(breakable:true)
 show figure.where(kind:table):f=>{
  if f.placement==none{block(width:100%,breakable:true,{if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)};show block:set block(breakable:true);f.body})}else{f}
 }
 show figure.caption.where(position:top):set block(sticky:true)
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(12pt,k,font:zh-sans))
 {
   set par(first-line-indent:0pt)
   centerline(tx(18pt,[#meta.title#if named and has(val("funding")) {super(size:.65em,typographic:false,[\*])}],font:zh-sans,weight:"bold"),below:9pt)
   byline()
   if named and (has(val("funding")) or cors.len()>0) {
     block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{
       row([基金项目：],val("funding"),size:9pt,below:3pt)
       for c in cors {
        let supplied=get(c,"email")
        let mail=if has(supplied) {supplied}else if selected.position(n=>n==c.name)==0 {val("corresponding_email_1")}else if selected.position(n=>n==c.name)==1 {val("corresponding_email_2")}else{""}
        row([△通讯作者：],[#c.name#if has(mail) {[, E-mail: #mail]}],size:9pt,below:0pt)
       }
     }))
     counter(footnote).update(0)
   }
   row([摘　要：],summary-text())
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:6pt)}
   if has(val("title_en")) or has(summary-text(english:true)) or meta.keywords_en_list.len()>0 {byline(english:true)}
   row([Abstract: ],summary-text(english:true),english:true)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true)}
 }
 slots.body
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if slots.at("bibliography",default:none) not in (none,[]) {
   section[参考文献]
   show "et al.":v=>emph(v)
   { {set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt);slots.at("bib_manual", default: none)};if slots.at("bib_entries",default:()).len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)}}
 }
 let render-appendix(doc) = {
   counter(heading).update(0)
   set heading(supplement: [附录], numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
     content
   }
   if cuts.len() == 0 {
     heading(numbering: none)[附录 A]
     counter(heading).update((1,))
     part(doc, "A")
   } else {
     for (i, start) in cuts.enumerate() {
       let stop = cuts.at(i + 1, default: nodes.len())
       nodes.at(start)
       let prefix = if i == 0 { nodes.slice(0, start) } else { () }
       part((prefix + nodes.slice(start + 1, stop)).join(), numbering("A", i + 1))
     }
   }
 }
 if "appendix" in slots { render-appendix(slots.appendix) }
}
