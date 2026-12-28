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
    centerline(tx(if english {10.5pt}else{14pt},names.join(if english {", "}else{"，"}),font:if english {f}else{zh-kai},weight:if english {"bold"}else{"regular"}),below:if english {6.75pt}else{28.8pt})
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(10.5pt,if english {[(#rows.join([;#linebreak()]))]}else{[（#rows.join("；")）]},font:f),below:if english {6.7pt}else{29.9pt})}
   }
 }
 let row(k,v,english:false,size:10.5pt,below:7.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:18pt - size,spacing:18pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:20mm,header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:24pt,all:true),leading:8.7pt,spacing:8.7pt)
 set heading(numbering:"1.1")
 show ref:r=>if r.element!=none and r.element.func()==heading and r.element.numbering==none {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   let first=query(heading).at(0,default:none)
   let intro=d==1 and first!=none and first.location()==it.location() and it.body in ([引言],[引 言],[前言],[前 言])
   if intro {counter(heading).update(0)}
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {10.35pt}else{0pt},below:if d==1 {20.85pt}else{0pt},tx(if d==1 {14pt}else{12pt},[#if it.numbering!=none {if intro {[0]}else{counter(heading).display(it.numbering)};h(.5em)}#it.body],font:if d<=2 {zh-sans}else{zh-serif},weight:"bold"))
 }
 set footnote(numbering:"1")
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
 set math.equation(numbering:"(1)")
 set table(stroke:none,inset:(x:4pt,y:2pt))
 show table:set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,top-edge:10.5pt,bottom-edge:0pt)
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
     tx(10.5pt,[#cap.supplement#context cap.counter.display(cap.numbering)#h(.55em)#zh],font:zh-sans,weight:"bold")
   }else{tx(10.5pt,zh,font:zh-sans,weight:"bold")}
   if cut!=none and cut + 1 < pieces.len() {
     linebreak()
     tx(10.5pt,[#if cap.numbering!=none {[#(if tabled {"Tab."}else{"Fig."})#context cap.counter.display(cap.numbering)#h(.55em)]}#pieces.slice(cut + 1).join()],font:latin-serif,weight:"bold")
   }
 }))
 let section(k)=block(sticky:true,above:10.35pt,below:6.5pt,tx(10.5pt,k,font:zh-sans,weight:"bold"))
 {
   set par(first-line-indent:0pt,leading:8.7pt,spacing:8.7pt)
   v(25.4pt)
   centerline(tx(22pt,meta.title,font:zh-sans,weight:"bold"),below:36.4pt)
   byline()
   if named {
    let bio=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
    if has(val("funding")) or has(bio) {
      block(height:0pt,above:0pt,below:0pt,footnote(numbering:n=>[],{
       row([基金项目：],val("funding"),size:9pt,below:5.5pt)
       row([作者简介：],bio,size:9pt,below:0pt)
       v(15.3pt)
      }))
      counter(footnote).update(0)
    }
   }
   pad(x:21.14pt,{
    row([摘要：],slots.at("abstract",default:none))
    if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"))}
    if has(val("classification_code")) or has(val("document_code")) {
      row([], [#if has(val("classification_code")) [#strong[中图分类号：]#val("classification_code")]#if has(val("classification_code")) and has(val("document_code")) {h(2em)}#if has(val("document_code")) [#strong[文献标识码：]#val("document_code")]])
    }
   })
   if has(val("title_en")) {centerline(tx(14pt,val("title_en"),font:latin-serif,weight:"bold"),above:22pt,below:8.2pt)}
   byline(english:true)
   pad(x:21.14pt,{
    row([Abstract: ],slots.at("abstract-en",default:none),english:true)
    if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true)}
   })
   if has(slots.at("abstract-en",default:none)) {v(16pt)}
 }
 slots.body
 if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
 if (slots.bibliography not in (none,[])) {section[参考文献];render-bib(slots.at("bib_manual",default:none), leading: 6.5pt, entry-spacing: 6.5pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:6.5pt,entry-spacing:6.5pt)}}
 if "appendix" in slots {{
      let ap-content=slots.appendix
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
}
