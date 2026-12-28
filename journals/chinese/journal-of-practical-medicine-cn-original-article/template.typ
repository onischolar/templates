#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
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
 let cor=if has(val("corresponding_author")) {au.find(a=>a.name==val("corresponding_author"))}else if flagged.len()==1 {flagged.first()}else{none}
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
     let signs=if units.len()>1 {ids.join(",")}else{""}
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(10.5pt,names.join(if english {", "}else{"，"}),font:f),below:4pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    for u in rows {block(width:100%,above:0pt,below:0pt,tx(10.5pt,if english {emph(u)}else{u},font:f))}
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
 set page(paper:"a4",margin:(x:54pt,y:72pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:4.5pt,spacing:4.5pt)
 set heading(numbering:(..nn)=>{
   let n=nn.pos()
   if n.len()<=3 {numbering("1.1.1",..n)}else{numbering("（1）",n.last())}
 })
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   let intro=d==1 and repr(it.body)=="[引言]" and counter(heading).get().first()==1
   let label=tx(10.5pt,[#if it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body],weight:if d==1 {"bold"}else{"regular"})
   if intro {counter(heading).update(0)}
   else if d>=4 {[#label#h(.5em)]}
   else {block(sticky:true,above:4.5pt,below:4.5pt,{set par(first-line-indent:0pt);label})}
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:latin-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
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
 show figure.where(kind:table):set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let section(k)=block(sticky:true,above:9pt,below:4.5pt,tx(10.5pt,k,weight:"bold"))
 {
   set par(first-line-indent:0pt)
   centerline(tx(14pt,meta.title,font:zh-sans,weight:"bold"),below:3pt)
   byline()
   if named {
    let mail=if cor==none {""}else{get(cor,"email")}
    row([基金项目：],val("funding"),below:0pt)
    let firstbio=if has(val("first_author_bio")) {val("first_author_bio")}else{slots.at("biography",default:none)}
    row([第一作者：],firstbio,below:0pt)
    let cb=val("corresponding_bio")
    if has(cb) {row([通信作者：],cb,below:0pt)}
    else if cor!=none {row([通信作者：],[#cor.name#if has(mail) {[, E-mail: #mail]}],below:0pt)}
   }
   row([【摘要】　],summary-text())
   if meta.keywords_list.len()>0 {row([【关键词】　],meta.keywords_list.join("；"))}
   if has(val("title_en")) {row([],val("title_en"),english:true,below:0pt)}
   byline(english:true)
   row([【Abstract】 ],summary-text(english:true),english:true)
   if meta.keywords_en_list.len()>0 {row([【Key words】 ],meta.keywords_en_list.join("; "),english:true)}
 }
 oni-run-in-headings(slots.body,levels:(4,5,6))
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if named {
   row([〖Author contributions〗 ],val("contributions_en"),english:true)
   row([〖Conflict of interest〗 ],val("conflict_en"),english:true)
 }
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {section[参考文献];slots.at("bib_manual",default:none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:4.5pt,entry-spacing:4.5pt)}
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
