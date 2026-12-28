#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
 let named=not meta.is_blind
 let people=if named {meta.authors}else{()}
 let get(o,k)={let v=o.at(k,default:"");if v==none {""}else{v}}
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let aff(a)=a.at("affiliation_list",default:()).filter(u=>has(get(u,"name")))
 let rec=people.map(aff).flatten()
 let units=rec.map(u=>u.name).dedup()
 let own(a)=aff(a).map(u=>u.name).dedup()
 let no(s)=units.position(u=>u==s)+1
 let en(s)={let u=rec.find(u=>u.name==s and has(get(u,"name_en")));if u==none {""}else{u.name_en}}
 let tx(s,x,font:zh-serif,weight:"regular")=text(font:font,size:s,weight:weight,top-edge:s,bottom-edge:0pt,x)
 let centered(x,above:0pt,below:0pt)=block(width:100%,above:above,below:below,sticky:true,align(center,x))
 let byline(english:false)={
  let field=if english {"name_en"}else{"name"}
  let current=people.filter(a=>has(get(a,field)))
  let known=current.map(own).flatten().dedup()
  let font=if english {latin-serif}else{zh-serif}
  if current.len()>0 {
   let names=current.map(a=>{let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)));[#get(a,field)#if units.len()>1 and ids.len()>0 {super(size:.65em,typographic:false,ids.join(","))}]})
   centered(tx(if english {14pt}else{12pt},names.join(if english {", "}else{"，"}),font:font),below:if english {5pt}else{3.6pt})
   let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
   if rows.len()>0 {centered(tx(if english {10.5pt}else{9pt},if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:font),below:if english {4pt}else{6.6pt})}
  }
 }
 let row(label,x,english:false)=if has(x) {
  let s=if english {10.5pt}else{9pt}
  set par(first-line-indent:0pt,leading:15.6pt - s,spacing:15.6pt - s)
  block(width:100%,above:0pt,below:15.6pt - s,breakable:true,tx(s,[#tx(s,label,font:if english {latin-serif}else{zh-sans},weight:if english {"bold"}else{"regular"})#x],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:people.map(a=>a.name))
 set page(paper:"a4",columns:2,margin:(x:42.55pt,y:62.35pt),header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:5.4pt,spacing:5.4pt)
 set heading(numbering:"1.1")
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
 show heading:it=>context {
  let d=it.at("depth",default:1)
  let first=query(heading).at(0,default:none)
  let intro=d==1 and first!=none and first.location()==it.location() and it.body in ([引言],[引 言])
  if intro {counter(heading).update(0)}
  set par(first-line-indent:0pt)
  block(sticky:true,above:if d==1 {8pt}else{3.6pt},below:0pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {if intro {[0]}else{counter(heading).display(it.numbering)};h(.5em)}#it.body],font:zh-sans))
 }
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:3pt,y:1.5pt))
 show table:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show table:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
 show table:t=>{
  let hd=t.children.at(0,default:none)
  if hd!=none and hd.func()==table.header and not t.children.any(c=>c.func()==table.hline or c.func()==table.vline) {
   table(columns:t.columns,align:t.at("align",default:auto),table.header(table.hline(stroke:.75pt),..hd.children,table.hline(stroke:.45pt)),..t.children.slice(1),table.hline(stroke:.75pt))
  }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 show figure.where(kind:table): f=>context {
    if f.placement==none and measure(f.body,width:300pt).height>210pt{
      block(width:100%,breakable:true,{
        if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
        {show block:set block(breakable:true);f.body}
      })
    }else{f}
  }
 show figure.where(kind:table):set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 set figure.caption(separator:h(.5em))
 show figure.caption:set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let mark(x)=block(sticky:true,above:7pt,below:0pt,tx(10.5pt,x,font:zh-sans))
 set columns(gutter:44pt)
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  set par(first-line-indent:0pt,leading:3.6pt,spacing:3.6pt)
  centered(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:7.6pt)
  byline()
  block(width:100%,inset:(x:21pt),breakable:true,{
   row([摘　要：],slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
   if has(val("classification_code")) or has(val("document_code")) {row([], [#if has(val("classification_code")) {[#tx(9pt,[中图分类号：],font:zh-sans)#val("classification_code")]}#if has(val("classification_code")) and has(val("document_code")) {h(1.5em)}#if has(val("document_code")) {[#tx(9pt,[文献标识码：],font:zh-sans)#val("document_code")]}])}
  })
 }))
 let place-private(body)={
  let bio=if has(val("author_biography")) {val("author_biography")}else{slots.at("biography",default:none)}
  let notes=if named {((label:[基金项目：],value:val("funding")),(label:[作者简介：],value:bio),(label:[通讯作者：],value:val("corresponding_details"))).filter(x=>has(x.value))}else{()}
  if notes.len()==0 {body}else{
   let parts=body.at("children",default:(body,))
   let started=false
   let stop=parts.len()
   for (i,ch) in parts.enumerate() {
    let f=ch.func()
    if started and f in (parbreak,heading) {stop=if f==parbreak {i+1}else{i};break}
    if f in (text,strong,emph,link,cite,quote) or (f==raw and not ch.at("block",default:false)) {started=true}
   }
   parts.slice(0,stop).join()
   block(width:100%,above:7.8pt,below:7.8pt,breakable:true,{
    set text(font:zh-serif,size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:8.1pt,spacing:8.1pt)
    for m in notes {block(above:0pt,below:0pt,inset:(left:37.5pt),[#h(-37.5pt)#tx(7.5pt,m.label,font:zh-sans)#m.value])}
   })
   parts.slice(stop).join()
  }
 }
 [
  #place-private(slots.body)
  #if "appendix" in slots {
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
  #if named and "acknowledgements" in slots {mark[致谢];slots.acknowledgements}
  #if (slots.at("bibliography",default:none) not in (none,[],[ ])) {mark[参考文献：];({render-bib(slots.at("bib_manual", default: none), leading:5.1pt, entry-spacing:5.1pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5.1pt,entry-spacing:5.1pt)}})}
 ]
 if has(val("title_en")) or "abstract-en" in slots or meta.keywords_en_list.len()>0 {
  place(bottom,scope:"parent",float:true,clearance:0pt,block(width:100%,{
  set par(first-line-indent:0pt,leading:5.1pt,spacing:5.1pt)
  set text(font:latin-serif,lang:"en",size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
  if has(val("title_en")) {centered(tx(16pt,val("title_en"),font:latin-serif,weight:"bold"),above:10pt,below:7pt)}
  byline(english:true)
  row([Abstract: ],slots.at("abstract-en",default:none),english:true)
  if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true)}
  }))
 }
}
