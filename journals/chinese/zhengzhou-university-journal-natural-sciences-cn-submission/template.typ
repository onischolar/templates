
#import "/__oni__/bib.typ": render-bib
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
 let centerline(x,above:0pt,below:0pt)=block(width:100%,sticky:false,above:above,below:below,align(center,x))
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
    centerline(tx(if english {10.5pt}else{14pt},names.join(if english {", "}else{"，"}),font:f),below:if english {5pt}else{5pt})
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9pt,if english {[(#rows.join([;#linebreak()]))]}else{[（#rows.join("；")）]},font:f),below:if english {8pt}else{8pt})}
   }
 }
 let row(k,v,english:false,size:9pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:16.55pt - size,spacing:16.55pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#text(font:if english {latin-serif}else{zh-sans},weight:"bold",k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set columns(gutter:21.25pt)
 set page(columns:2,paper:"a4",margin:(x:48.2pt,top:62.3pt,bottom:42.55pt),header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:8.8pt,spacing:8.8pt)
 set heading(numbering:"1.1.1")
 let is-intro(x)=x.func()==heading and x.at("depth",default:1)==1 and repr(x.body) in ("[引言]","[0 引言]","[0　引言]")
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   if is-intro(it) {
     block(sticky:true,above:9pt,below:6pt,tx(14pt,[0　引言],font:zh-sans,weight:"bold"))
     counter(heading).update(0)
   }else {
     block(sticky:true,above:if d==1 {9pt}else{4pt},below:4pt,tx(if d==1 {14pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d<=2 {zh-sans}else{zh-kai},weight:if d<=2 {"bold"}else{"regular"}))
   }
 }
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:90pt,stroke:.5pt),gap:2.5pt,clearance:6pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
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
     tx(9pt,[#cap.supplement#context cap.counter.display(cap.numbering)#h(.55em)#zh],font:zh-sans,weight:"bold")
   }else{tx(9pt,zh,font:zh-sans,weight:"bold")}
   if cut!=none and cut + 1 < pieces.len() {
     linebreak()
     tx(9pt,[#if cap.numbering!=none {[#(if tabled {"Table "}else{"Fig. "})#context cap.counter.display(cap.numbering)#h(.55em)]}#pieces.slice(cut + 1).join()],font:latin-serif,weight:"bold")
   }
 }))
 let section(k)=block(sticky:true,above:10.35pt,below:6.5pt,tx(12pt,k,font:zh-sans,weight:"bold"))
 place(top,scope:"parent",float:true,clearance:8pt,{
   set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
   centerline(tx(18pt,meta.title,font:zh-sans,weight:"bold"),below:14pt)
   byline()
   pad(x:20.15pt,{
    row([摘要：],slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
    let cc=val("classification_code")
    let dc=val("document_code")
    if has(cc) or has(dc) {row([],[#if has(cc) {strong[中图分类号：];cc}#if has(dc) {if has(cc){h(2em)};strong[文献标志码：];dc}])}
   })
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:12pt,below:8pt)}
   if has(val("title_en")) or has(slots.at("abstract-en",default:none)) or meta.keywords_en_list.len()>0 {byline(english:true)}
   pad(x:20.15pt,{
    row([Abstract: ],slots.at("abstract-en",default:none),english:true,size:10.5pt)
    if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true)}
   })
   if has(slots.at("abstract-en",default:none)) {v(8pt)}
  })
   if named {
    let bio=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
    if has(val("funding")) or has(bio) or has(val("corresponding_bio")) {
      block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{
       row([基金项目：],val("funding"),size:7.5pt,below:0pt)
       row([第一作者：],bio,size:7.5pt,below:0pt)
       row([通信作者：],val("corresponding_bio"),size:7.5pt,below:0pt)
      }))
      counter(footnote).update(0)
    }
   }
 let body=slots.body

 let article={
   body
   if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
   if (slots.at("bibliography",default:none) not in (none,[],[ ])) {
     section[参考文献]
     set text(font:(..latin-serif,..zh-serif).dedup(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
     ({render-bib(slots.at("bib_manual", default: none), leading:6.25pt, entry-spacing:6.25pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6.25pt,entry-spacing:6.25pt)}})
   }
   if "appendix" in slots {
    let appendix-content = slots.appendix
    context {
      let heading-before = counter(heading).get()
      let image-before = counter(figure.where(kind:image)).get()
      let table-before = counter(figure.where(kind:table)).get()
      let equation-before = counter(math.equation).get()
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        let appendix-number(..nums) = {
          let ns = nums.pos()
          if ns.len() == 1 { "附录 "+numbering("A",ns.first()) }
          else { numbering("A.1",..ns) }
        }
        let appendix-item-number(n) = numbering("A",calc.max(1,counter(heading).get().first()))+str(n)
        set heading(numbering:appendix-number,supplement:[附录])
        set figure(numbering:appendix-item-number)
        show figure.where(kind:image):set figure(numbering:appendix-item-number)
        show figure.where(kind:table):set figure(numbering:appendix-item-number)
        set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show math.equation.where(block:true):set math.equation(numbering:n=>"("+appendix-item-number(n)+")")
        show heading.where(level:1): h=>{
          counter(figure.where(kind:image)).update(0)
          counter(figure.where(kind:table)).update(0)
          counter(math.equation).update(0)
          h
        }
        let appendix-children=appendix-content.fields().at("children",default:(appendix-content,))
        if not appendix-children.any(x=>x.func()==heading and x.fields().at("depth",default:0)==1) {
          heading(numbering:none)[附录 A]
        }
        appendix-content
      }
      counter(heading).update(heading-before)
      counter(figure.where(kind:image)).update(image-before)
      counter(figure.where(kind:table)).update(table-before)
      counter(math.equation).update(equation-before)
    }
  }
 }
 article
}
