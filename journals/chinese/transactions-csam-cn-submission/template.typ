#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={

  let manual=slots.at("bib_manual", default: none)
  {set par(first-line-indent:0pt);set par(hanging-indent:hanging-indent) if mode=="hanging";set par(leading:leading) if leading!=auto;set par(spacing:entry-spacing) if entry-spacing!=auto;manual}
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
#let oni-template(meta:(:),slots:(:))={
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(o,k)=o.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let records=authors.map(a=>a.at("affiliation_list",default:())).flatten().filter(u=>has(get(u,"name")))
 let keys=records.map(u=>u.name).dedup()
 let en(k)={let r=records.find(u=>u.name==k and has(get(u,"name_en")));if r!=none {r.name_en}}
 let txt(s,c,f:zh-serif,w:"regular")=text(font:f,size:s,weight:w,top-edge:s,bottom-edge:0pt,c)
 let line(c,above:0pt,below:0pt,centered:false)=block(width:100%,above:above,below:below,breakable:true,if centered {align(center,c)}else{c})
 let byline(english:false)={
   let p=if english {"name_en"}else{"name"}
   let aa=authors.filter(a=>has(get(a,p)))
   let names=aa.map(a=>{
     let unit=a.at("affiliation_list",default:()).map(u=>u.name).dedup().filter(k=>k in keys and (not english or en(k)!=none))
     let marks=unit.map(k=>str(keys.position(u=>u==k)+1))
     [#a.at(p)#if keys.len()>1 and marks.len()>0 {super(marks.join(","))}]
   })
   if names.len()>0 {
     line(txt(12pt,names.join(if english {", "}else{"，"}),f:if english {latin-serif}else{zh-serif}),below:6pt,centered:true)
     let refs=keys.enumerate().filter(((_,k))=>not english or en(k)!=none).map(((i,k))=>[#if keys.len()>1 {[#(i+1). ]}#if english {en(k)}else{k}])
     if refs.len()>0 {line(txt(12pt,if english {[(#refs.join(linebreak()))]}else{[（#refs.join("；")）]},f:if english {latin-serif}else{zh-serif}),below:6pt,centered:true)}
   }
 }
 let optional(k,x)=if has(x) {line([#strong(k)#x])}
 let front-notes=(("收稿日期：","received_date"),("修回日期：","revised_date"),("基金项目：","funding"),("作者简介：","first_author_bio"),("通信作者：","corresponding_details"))
 let note-lines=front-notes.filter(((_,k))=>has(val(k))).map(((t,k))=>[#strong(t)#val(k)])
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(leading:5.5pt,spacing:5.5pt,first-line-indent:(amount:21pt,all:true),justify:true)
 set heading(numbering:"1.1")
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   let first=query(heading).at(0,default:none)
   let intro=d==1 and first!=none and first.location()==hd.location() and hd.body in ([引言],[引 言])
   if intro {counter(heading).update(0)}
   set par(first-line-indent:0pt)
   block(sticky:true,above:10pt,below:6pt,txt(12pt,[#if not intro and hd.numbering!=none {counter(heading).display(hd.numbering);h(.65em)}#hd.body],f:zh-sans,w:"bold"))
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show footnote.entry:n=>if n.note.numbering!=none and numbering(n.note.numbering,1)==[] {n.note.body}else{n}
 set table(stroke:none,inset:(x:4pt,y:3pt))
 show table:set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt)
 show table:t=>{
   let head=t.children.at(0,default:none)
   if head!=none and head.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
      table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..head.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt)
   line(txt(18pt,[#meta.title#if named and has(val("funding")) {super[\*]}],f:zh-sans,w:"bold"),below:10pt,centered:true)
   if named and note-lines.len()>0 {
     block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],note-lines.join(linebreak())))
     counter(footnote).update(0)
   }
   if named {byline()}
   optional("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {optional("关键词：",meta.keywords_list.join("；"))}
   let c=val("classification_code")
   let a=val("article_code")
   if has(c) or has(a) {
     set par(justify:false)
     let cls=txt(9pt,[#strong[中图分类号：]#c])
     let code=txt(9pt,[#strong[文献标识码：]#a])
     line(if has(c) and has(a) {grid(columns:(1fr,1fr),column-gutter:8pt,cls,align(right,code))} else if has(c) {cls} else {code})
   }
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(16pt,val("title_en"),f:latin-serif,w:"bold"),above:12pt,below:9pt,centered:true)}
     if named {byline(english:true)}
     optional("Abstract: ",slots.at("abstract-en",default:none))
     if has(val("english_abstract_zh")) {line(txt(10.5pt,val("english_abstract_zh")))}
     if meta.keywords_en_list.len()>0 {optional("Key words: ",meta.keywords_en_list.join("; "))}
   }
 }
 v(10pt)
 slots.body
 if named and "acknowledgements" in slots {line(strong[致谢],above:10pt);slots.acknowledgements}
 if (slots.at("bibliography",default:none) not in (none,[],[ ])) {line(txt(9pt,strong[参 考 文 献]),above:10pt,centered:true);manual-and-structured-bib(slots,mode:"hanging",entries:slots.bib_entries,leading:6pt,entry-spacing:6pt)}
 let render-appendix(doc, lab: "附录", formula-label: [式], flow: x => x, heading-style: none) = {
   counter(heading).update(0)
   set heading(supplement: lab, numbering: (..args) => {
     let ns = args.pos()
     if ns.len() == 1 { lab + " " + numbering("A", ns.first()) }
     else { numbering("A.1", ..ns) }
   })
   show heading.where(level: 1): h => if heading-style == none { h } else { context {
     let n = if h.numbering == none { [] } else { numbering(h.numbering, ..counter(heading).at(h.location())) }
     heading-style(if n == [] { h.body } else { [#n #h.body] })
   }}
   let nodes = doc.fields().at("children", default: (doc,))
   let cuts = range(nodes.len()).filter(i => nodes.at(i).func() == heading and nodes.at(i).fields().at("depth", default: 1) == 1)
   let part(content, letter) = {
     for kind in (image, table) { counter(figure.where(kind: kind)).update(0) }
     counter(math.equation).update(0)
     let num(n) = letter + str(n)
     show figure.where(kind: image).or(figure.where(kind: table)): set figure(numbering: num)
     show math.equation.where(block: true): set math.equation(numbering: n => "(" + num(n) + ")", supplement: formula-label)
     flow(content)
   }
   if cuts.len() == 0 {
     heading(numbering: none)[#lab A]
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
 if "appendix" in slots {
   render-appendix(slots.appendix,heading-style:v=>line(strong(v),above:10pt))
 }
}
