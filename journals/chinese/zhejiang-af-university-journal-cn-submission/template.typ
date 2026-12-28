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
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:true,above:above,below:below,align(center,x))
 let byline(english:false)={
   let k=if english {"name_en"}else{"name"}
   let f=if english {latin-serif}else{zh-fangsong}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 {ids} else {()})
     [#get(a,k)#if signs.len()>0 {super(size:.65em,typographic:false,signs.join(","))}]
    })
    centerline(tx(if english {10.5pt}else{12pt},names.join(if english {", "}else{"，"}),font:f),below:if english {14pt}else{13.3pt})
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {
      set par(first-line-indent:0pt,leading:14.4pt,spacing:14.4pt)
      block(width:100%,above:0pt,below:if english {60.9pt}else{61.2pt},breakable:true,align(left,
        tx(9pt,if english {[(#rows.join("; "))]}else{[(#rows.join("；"))]},font:if english {latin-serif}else{zh-serif})))
    }
   }
 }
 let row(k,v,english:false,size:9pt,below:4.5pt,scale:23.4pt,face:zh-kai)=if has(v) {
   set par(first-line-indent:0pt,leading:scale - size,spacing:scale - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#text(font:if english {latin-sans}else{zh-strong},weight:"bold",k)#v],font:if english {latin-serif}else{face}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(left:62.35pt,right:62.35pt,top:72pt,bottom:72pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:12.9pt,spacing:12.9pt)
 set heading(numbering:"1.1")
 show ref:r=>if r.element!=none and r.element.func()==heading and (r.element.numbering==none or r.element.depth>3) {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {9pt}else{5pt},below:5pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none and d<=3 {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d==1 {zh-fangsong}else if d==2 {zh-strong}else if d==3 {zh-kai}else{zh-serif},weight:if d==2 {"bold"}else{"regular"}))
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
 show table:set text(font:(..latin-serif,..zh-serif).dedup(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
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
   let tab=cap.kind==table
   let pieces=cap.body.at("children",default:(cap.body,))
   let cut=pieces.position(x=>x.func()==linebreak or x.func()==parbreak)
   let zh=if cut==none {cap.body}else{pieces.slice(0,cut).join()}
   set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
   tx(10.5pt,[#if cap.numbering!=none {cap.supplement;tx(7.5pt,context cap.counter.display(cap.numbering),font:latin-serif);h(.55em)}#zh],font:if tab {zh-strong}else{zh-kai},weight:if tab {"bold"}else{"regular"})
   if cut!=none and cut + 1 < pieces.len() {
     linebreak()
     tx(7.5pt,[#if cap.numbering!=none {[#(if tab {"Table "}else{"Figure "})#context cap.counter.display(cap.numbering)#h(.55em)]}#pieces.slice(cut+1).join()],font:latin-serif)
   }
 }))
 let section(k)=block(sticky:true,above:10pt,below:5pt,tx(11pt,k,font:zh-strong,weight:"bold"))
 let emails(who)=who.map(a=>get(a,"email")).filter(has).dedup().map(em=>link("mailto:"+em,em)).join("; ")
 let summary(english:false)={
   let x=slots.at(if english {"abstract-en"}else{"abstract"},default:none)
   if has(x) {x} else {
    let labels=if english {("[Objective]","[Method]","[Result]","[Conclusion]")}else{("【目的】","【方法】","【结果】","【结论】")}
    ("objective","method","result","conclusion").enumerate().map(((i,k))=>{
      let v=val("structured_"+k+(if english {"_en"}else{""}))
      if has(v) {[#strong(labels.at(i))#if english {h(.3em)}#v]}else{[]}
    }).filter(has).join(if english {" "}else{[　]})
   }
 }
 let identity()=if named and (has(val("funding")) or has(val("first_author_biography")) or has(val("first_orcid")) or has(val("corresponding_biography")) or has(val("corresponding_orcid")) or has(emails(au)) or has(slots.at("biography",default:none))) {
   block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],{
   let first=if au.len()>0 {(au.first(),)}else{()}
   let ce=au.filter(a=>a.at("corresponding",default:false))
   let bio=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
   let who(k,b,os,people)={
     let em=emails(people)
     let orcid=val(os)
     if has(b) or has(orcid) or has(em) {
       row(k,[#if has(b) {b}#if has(orcid) {[ (ORCID: #orcid)]}#if has(em) {[。E-mail: #em]}],face:zh-serif,scale:12pt,below:2pt)
     }
   }
   row([基金项目：],val("funding"),face:zh-serif,scale:12pt,below:2pt)
   who([作者简介：],bio,"first_orcid",first)
   who([通信作者：],val("corresponding_biography"),"corresponding_orcid",ce)
   v(17pt,weak:false)
   }))
   counter(footnote).update(0)
 }
 let with-totals(x,english:false)=if has(x) {context {
   let figs=query(figure.where(kind:image)).len()
   let tabs=query(figure.where(kind:table)).len()
   let refs=slots.bib_entries.len()
   [#x#h(.5em)#box(if english {[\[Ch, #figs fig. #tabs tab. #refs ref.\]]}else{[图 #figs 表 #tabs 参 #refs]})]
 }}
 {
   set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
   v(4.1pt,weak:false)
   centerline(tx(18pt,meta.title,font:zh-strong,weight:"bold"),below:if au.len()>0 {36.6pt}else{14.4pt})
   identity()
   byline()
   row([摘要：],with-totals(summary()),below:14.4pt)
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),below:5pt)}
   if has(val("title_en")) {centerline(tx(16pt,val("title_en"),font:latin-serif),above:52.8pt,below:if au.len()>0 {38.2pt}else{12.9pt})}
   byline(english:true)
   row([Abstract: ],with-totals(summary(english:true),english:true),english:true,size:10.5pt,scale:23.4pt,below:12.9pt)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true,size:10.5pt,scale:21pt,below:5pt)}
 }
 {
   slots.body
   if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
   if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
     context section([#(counter(heading).get().first() + 1) #h(.5em)参考文献])
     set text(font:(..latin-serif,..zh-serif).dedup(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
     slots.at("bib_manual",default:none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9pt,entry-spacing:9pt)
   }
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
