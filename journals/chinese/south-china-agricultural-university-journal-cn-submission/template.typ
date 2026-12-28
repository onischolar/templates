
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
    centerline(tx(if english {10.5pt}else{12pt},names.join(if english {", "}else{"，"}),font:f),below:6pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {
      set par(first-line-indent:0pt,leading:14.4pt,spacing:14.4pt)
      block(width:100%,above:0pt,below:10pt,breakable:true,align(left,
        tx(9pt,if english {[(#rows.join("; "))]}else{[(#rows.join("；"))]},font:if english {latin-serif}else{zh-serif})))
    }
   }
 }
 let row(k,v,english:false,size:9pt,below:4.5pt,scale:23.4pt,face:zh-kai)=if has(v) {
   set par(first-line-indent:0pt,leading:scale - size,spacing:scale - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#text(font:if english {latin-sans}else{zh-strong},weight:"bold",k)#v],font:if english {latin-serif}else{face}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(left:72pt,right:72pt,top:72pt,bottom:72pt),header:none,numbering:"1",number-align:center+bottom)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:12.9pt,spacing:12.9pt)
 set par.line(numbering:n=>tx(8pt,str(n),font:latin-serif),numbering-scope:"document",number-margin:left,number-clearance:12pt)
 show table:set par.line(numbering:none)
 show footnote.entry:set par.line(numbering:none)
 set heading(numbering:"1.1")
 show ref:r=>if r.element!=none and r.element.func()==heading and (r.element.numbering==none or r.element.depth>3) {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {9pt}else{5pt},below:5pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none and d<=3 {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d<=3 {zh-strong}else{zh-serif},weight:if d<=2 {"bold"}else{"regular"}))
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
 show figure.where(kind:table):f=>block(width:100%,breakable:true,{
   if f.caption!=none{block(sticky:true,above:0pt,below:f.gap,f.caption)}
   show block:set block(breakable:true)
   f.body
 })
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
    let labels=if english {("[Objective]","[Method]","[Result]","[Conclusion]")}else{("〖目的〗","〖方法〗","〖结果〗","〖结论〗")}
    ("objective","method","result","conclusion").enumerate().map(((i,k))=>{
      let v=val("structured_"+k+(if english {"_en"}else{""}))
      if has(v) {[#strong(labels.at(i))#if english {h(.3em)}#v]}else{[]}
    }).filter(has).join(if english {" "}else{[　]})
   }
 }
 let identity()=if named and (has(val("submitted_date")) or has(val("funding")) or has(val("first_author_biography")) or has(val("corresponding_biography")) or has(emails(au)) or has(slots.at("biography",default:none))) {
   block(height:0pt,above:0pt,below:0pt,footnote(numbering:_=>[],{
   let first=if au.len()>0 {(au.first(),)}else{()}
   let ce=au.filter(a=>a.at("corresponding",default:false))
   let bio=if has(val("first_author_biography")) {val("first_author_biography")}else{slots.at("biography",default:none)}
   let who(k,b,people)={
     let em=emails(people)
     if has(b) or has(em) {
       row(k,[#if has(b) {b}#if has(em) {[。E-mail: #em]}],face:zh-serif,scale:12pt,below:2pt)
     }
   }
   row([收稿日期：],val("submitted_date"),face:zh-serif,scale:12pt,below:2pt)
   who([作者简介：],bio,first)
   who([通信作者：],val("corresponding_biography"),ce)
   row([基金项目：],val("funding"),face:zh-serif,scale:12pt,below:2pt)
   }))
   counter(footnote).update(0)
 }
 {
   set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
   centerline(tx(18pt,meta.title,font:zh-strong,weight:"bold"),below:12pt)
   identity()
   byline()
   row([摘要：],summary(),below:14.4pt)
   if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),below:5pt)}
   row([中图分类号：],val("classification"),below:5pt)
   if has(val("title_en")) {centerline(tx(16pt,val("title_en"),font:latin-serif),above:10pt,below:10pt)}
   byline(english:true)
   row([Abstract: ],summary(english:true),english:true,size:10.5pt,scale:23.4pt,below:12.9pt)
   if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true,size:10.5pt,scale:21pt,below:5pt)}
 }
 {
   slots.body
   if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
   if slots.bibliography not in (none,[],[ ]) {
     section[参考文献]
     set text(font:(..latin-serif,..zh-serif).dedup(),size:7.5pt,top-edge:7.5pt,bottom-edge:0pt)
     {
       slots.at("bib_manual", default: none)
       if slots.bib_entries.len()>0 {
         oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:9pt,entry-spacing:9pt)
       }
     }
   }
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
}
