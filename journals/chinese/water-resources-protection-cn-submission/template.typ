#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): it => context {
    let step = text.size + par.leading
    if it.placement == none {
      set block(above: step, below: step);it
    } else {
      set place(clearance: calc.max(step.to-absolute(), place.clearance.to-absolute()))
      it
    }
  }
 show:oni-academic-defaults
 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let has(x)=x not in ("",none,[])
 let get(x,k)=x.at(k,default:none)
 let val(k)=get(meta,k)
 let units=authors.map(a=>a.affiliation_list).flatten()
 let order=units.map(u=>u.name).filter(has).dedup()
 let english(u)={let row=units.find(r=>r.name==u and has(get(r,"name_en")));if row!=none {row.name_en}}
 let num(u)=str(order.position(n=>n==u)+1)
 let tex(x,font:zh-serif,sz:10.5pt,w:"regular")=text(font:font,size:sz,weight:w,top-edge:sz,bottom-edge:0pt,x)
 let c(x)=align(center,block(width:100%,sticky:true,below:7pt,x))
 let byline(en:false)={
   let key=if en {"name_en"}else{"name"}
   let selected=authors.filter(a=>has(get(a,key)))
   let names=selected.map(a=>{
     let js=a.affiliation_list.map(u=>u.name).filter(n=>n in order and (not en or has(english(n)))).dedup()
     [#a.at(key)#if order.len()>1 and js.len()>0 {super(typographic:false,js.map(num).join(","))}]
   })
   let used=selected.map(a=>a.affiliation_list.map(u=>u.name)).flatten()
   let rows=order.filter(u=>u in used and (not en or has(english(u)))).map(u=>[#if order.len()>1 {[#num(u). ]}#if en {english(u)}else{u}])
   if names.len()>0 {c(tex(names.join(if en {", "}else{"，"}),font:if en {latin-serif}else{zh-fangsong},sz:14pt))}
   if rows.len()>0 {c(tex(rows.join("; "),font:if en {latin-serif}else{zh-fangsong},sz:9pt))}
 }
 let labeled(k,v,en:false)=if has(v) {
   set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
   block(width:100%,above:4pt,below:4pt,[
     #tex(k,font:if en {latin-serif}else{zh-sans},w:"bold")#tex(v,font:if en {latin-serif}else{zh-fangsong},sz:9pt)
   ])
 }
 let foot(k,v)=if has(v) {
  block(above:0pt,below:2pt,[#tex(k,font:zh-sans,sz:7.5pt,w:"bold")#tex(v,sz:7.5pt)])
 }
 let section(x)=block(sticky:true,above:9pt,below:5pt,tex(x,font:zh-sans,w:"bold"))
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),lang:"zh",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:5.5pt,spacing:5.5pt)
 context {
 let first=query(heading.where(level:1)).first(default:none)
 let intro=first!=none and first.body==[引言]
 set heading(numbering:(..xs)=>{
  let n=xs.pos()
  if intro {n.at(0)-=1}
  if n.len()==4 {numbering("a.",n.last())}else{numbering("1.1",..n)}
 })
 show heading:it=>context {
  let first=query(heading.where(level:1)).first(default:none)
  let intro=it.level==1 and it.body==[引言] and first!=none and first.location()==it.location()
  if not intro {
    set par(first-line-indent:0pt)
    block(sticky:true,above:if it.level==1 {10pt}else{6pt},below:3pt,inset:(left:if it.level==4 {21pt}else{0pt}),
      tex([#if it.numbering!=none {counter(heading).display(it.numbering); h(.45em)}#it.body],font:zh-sans,sz:if it.level==1 {12pt}else{10.5pt},w:"bold"))
  }
 }
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  let tab=if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
  if t.children.len()<=9 {block(breakable:false,tab)}else{tab}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.caption:set align(center)
 show figure.caption:set text(font:zh-strong,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 let bio=if has(val("author_bio")) {val("author_bio")}else{slots.at("biography",default:none)}
 let add-foot=named and (has(val("funding")) or has(bio) or has(val("corresponding_bio")) or has(val("cite_as")))
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show footnote.entry:n=>if n.note.numbering!=none and numbering(n.note.numbering,1)==[] {n.note.body}else{n}
 {
  set par(first-line-indent:0pt,justify:false,leading:5.5pt,spacing:5.5pt)
  c(tex(meta.title,font:zh-sans,sz:22pt,w:"bold"))
  byline()
  if add-foot {
   block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],{
    foot([基金项目：],val("funding"))
    foot([作者简介：],bio)
    foot([通信作者：],val("corresponding_bio"))
    foot([引文格式：],val("cite_as"))
   }))
   counter(footnote).update(0)
  }
  labeled([摘要：],slots.at("abstract",default:none))
  if meta.keywords_list.len()>0 {labeled([关键词：],meta.keywords_list.join("；"))}
  labeled([中图分类号：],val("classification"))
  if has(val("title_en")) {c(tex(val("title_en"),font:latin-serif,sz:16pt,w:"bold"))}
  byline(en:true)
  labeled([Abstract: ],slots.at("abstract-en",default:none),en:true)
  if meta.keywords_en_list.len()>0 {labeled([Key words: ],meta.keywords_en_list.join("; "),en:true)}
 }
 slots.body
 if named and "acknowledgements" in slots {section[致谢]; slots.acknowledgements}
 if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {section[参考文献];set text(size:9pt,top-edge:9pt,bottom-edge:0pt);(slots.at("bib_manual", default: none));oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)}
 if "appendix" in slots {
   let app-label = [附录]
   let app = slots.appendix
   let app-number(..args) = {
     let ns = args.pos()
     if ns.len() == 1 { [#app-label #numbering("A", ns.first())] } else { numbering("A.1", ..ns) }
   }
   let app-item-number(n) = [#numbering("A", calc.max(1, counter(heading).get().at(0, default: 1)))#n]
   set heading(numbering: app-number, supplement: app-label)
   counter(heading).update(0)
   counter(figure.where(kind: image)).update(0)
   counter(figure.where(kind: table)).update(0)
   counter(math.equation).update(0)
   show heading.where(level: 1): h => {
     counter(figure.where(kind: image)).update(0)
     counter(figure.where(kind: table)).update(0)
     counter(math.equation).update(0)
     h
   }
   show figure.where(kind: image): set figure(numbering: app-item-number)
   show figure.where(kind: table): set figure(numbering: app-item-number)
   show math.equation.where(block: true): set math.equation(numbering: n => [(#app-item-number(n))])
   let children = app.at("children", default: (app,))
   if not children.any(h => h.func() == heading and h.depth == 1) {
     heading(numbering: none, [#app-label A])
     counter(heading).update(1)
   }
   app
 }
  }
}
