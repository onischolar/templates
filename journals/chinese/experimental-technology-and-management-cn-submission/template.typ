#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let manual-and-structured-bib(slots, mode:"grid",entries:(),hanging-indent:2em,leading:auto,entry-spacing:auto)={
  let manual = slots.at("bib_manual", default: none)
  if manual != none {
    set par(first-line-indent: 0pt)
    set par(hanging-indent: hanging-indent) if mode == "hanging"
    set par(leading: leading) if leading != auto
    set par(spacing: entry-spacing) if entry-spacing != auto
    manual
  }
  if entries.len()>0{oni-bib-default(mode:mode,entries:entries,hanging-indent:hanging-indent,leading:leading,entry-spacing:entry-spacing)}
}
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
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-serif}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 {ids.join(",")}else{""})
     [#get(a,k)#if signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(if english {10.5pt}else{10.5pt},names.join(if english {", "}else{"，"}),font:f),below:if english {5pt}else{31pt})
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9pt,if english {[(#rows.join([;#linebreak()]))]}else{[（#rows.join("；")）]},font:f),below:if english {8pt}else{30pt})}
   }
 }
 let row(k,v,english:false,size:9pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:(if size==7.5pt {20.6pt}else if english {23.4pt}else{31.2pt}) - size,spacing:(if size==7.5pt {20.6pt}else if english {23.4pt}else{31.2pt}) - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#text(font:if english {latin-serif}else{zh-sans},weight:"bold",k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(left:90pt,right:90pt,top:72pt,bottom:72pt),header-ascent:17.7pt,header:context {if counter(page).get().first()>1 {align(bottom,std.line(length:210mm - 180pt,stroke:.75pt))}},footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:20.7pt,spacing:20.7pt)
 let ordinal(..args)={
   let n=args.pos()
   if n.len()<=3 {numbering("1.1",..n)}
   else if n.len()==4 {[#n.last()）]}
   else if n.len()==5 {[（#n.last()）]}
   else {numbering("①",n.last())}
 }
 set heading(numbering:ordinal)
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {27.3pt}else{20.7pt},below:if d==1 {27.3pt}else{20.7pt},tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d<=3 {zh-strong}else{zh-serif},weight:if d<=3 {"bold"}else{"regular"}))
 }
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:90pt,stroke:.5pt),gap:2.5pt,clearance:6pt)
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:(..latin-serif,..zh-serif).dedup(),size:9pt,top-edge:9pt,bottom-edge:0pt)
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
 show figure.caption:cap=>block(width:100%,sticky:cap.kind==table,align(center,{
   let tabled=cap.kind==table
   let pieces=cap.body.at("children",default:(cap.body,))
   let cut=pieces.position(x=>x.func()==linebreak or x.func()==parbreak)
   let zh=if cut==none {cap.body}else{pieces.slice(0,cut).join()}
   set par(first-line-indent:0pt,justify:false,leading:4.14pt,spacing:4.14pt)
   if cap.numbering!=none {
     tx(8pt,[#cap.supplement#context cap.counter.display(cap.numbering)#h(.55em)#zh],font:zh-sans,weight:"bold")
   }else{tx(8pt,zh,font:zh-sans,weight:"bold")}
   if cut!=none and cut + 1 < pieces.len() {
     linebreak()
     tx(8pt,[#if cap.numbering!=none {[#(if tabled {"Table "}else{"Fig. "})#context cap.counter.display(cap.numbering)#h(.55em)]}#pieces.slice(cut + 1).join()],font:latin-serif,weight:"bold")
   }
 }))

 let section(k)=block(sticky:true,above:10pt,below:5pt,tx(11pt,k,font:zh-strong,weight:"bold"))
 let emails(who)=who.map(a=>get(a,"email")).filter(has).dedup().map(em=>link("mailto:"+em,em)).join("; ")
 let identity-notes()=if named {
   let biography=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
   let first=if au.len()>0 {(au.first(),)}else{()}
   let e=emails(first)
   let ce=emails(au.filter(a=>a.at("corresponding",default:false)))
   if has(val("funding")) or has(biography) or has(val("corresponding_biography")) or has(e) or has(ce) {
     block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{
       row([基金项目：],val("funding"),below:13.1pt,size:7.5pt)
       row([作者简介：],biography,below:13.1pt,size:7.5pt)
       row([Email: ],e,english:true,below:13.1pt,size:7.5pt)
       row([通信作者：],val("corresponding_biography"),below:13.1pt,size:7.5pt)
       row([E-mail: ],ce,english:true,below:0pt,size:7.5pt)
     }))
     counter(footnote).update(0)
   }
 }
 {
   set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
   v(24.1pt,weak:false)
   centerline(tx(16pt,meta.title,font:zh-sans,weight:"bold"),below:40.1pt)
   byline()
   identity-notes()
   row([摘　要：],slots.at("abstract",default:none),below:22.2pt)
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),below:30.4pt)}
   if has(val("classification_code")) or has(val("document_code")) {
       row([], [#if has(val("classification_code")) [#strong[中图分类号：]#val("classification_code")]#if has(val("classification_code")) and has(val("document_code")) {h(2em)}#if has(val("document_code")) [#strong[文献标识码：]#val("document_code")]],below:54.6pt)
   }
 }
 {
   slots.body
   if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
   if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
     section[参考文献（References）]
     set text(font:(..latin-serif,..zh-serif).dedup(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
     manual-and-structured-bib(slots,mode:"flat",entries:slots.bib_entries,leading:5.4pt,entry-spacing:5.4pt)
   }
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:23.4pt,below:11pt)}
   byline(english:true)
   row([Abstract: ],slots.at("abstract-en",default:none),english:true,size:10.5pt,below:12.9pt)
   if meta.keywords_en_list.len()>0 {row([Keywords: ],meta.keywords_en_list.join("; "),english:true,size:10.5pt,below:12.9pt)}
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
