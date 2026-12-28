#import "/__oni__/bib.typ": render-bib
#import "/__oni__/bib.typ": oni-bib-default
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  show figure.where(kind: image): set block(above:15.6pt,below:15.6pt)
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
   let f=if english {latin-serif}else{zh-fangsong}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=ids.join(",")
     [#get(a,k)#if units.len()>1 and signs!="" {super(size:.65em,typographic:false,signs)}]
    })
    centerline(tx(if english {10.5pt}else{15pt},names.join(if english {", "}else{"，"}),font:f),below:9pt)
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(9pt,if english {[(#rows.join("; "))]}else{[（#rows.join("；")）]},font:if english {latin-serif}else{zh-serif}),below:7pt)}
   }
 }
 let row(k,v,english:false,size:10.5pt,below:4.5pt)=if has(v) {
   set par(first-line-indent:0pt,leading:15.4pt - size,spacing:15.4pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#strong(k)#v],font:if english {latin-serif}else{zh-serif}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",margin:(left:53pt,right:53pt,top:77pt,bottom:46pt),header-ascent:13pt,header:context {if counter(page).get().first()>1 {line(length:100%,stroke:.65pt)}},footer:none,numbering:none,columns:2)
 set columns(gutter:26pt)
 set text(font:zh-serif,size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:5.1pt,spacing:5.1pt)
 set heading(numbering:(..nn)=>{
   let n=nn.pos()
   numbering("1.1.1.1",..n)
 })
 show heading:it=>context {
   let d=it.at("depth",default:1)
   block(sticky:true,above:7.8pt,below:5.1pt,{
     set par(first-line-indent:0pt)
     tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none {counter(heading).display(it.numbering);h(1em)}#it.body],font:if d==1 {zh-sans}else if d==3 {zh-kai}else{zh-serif},weight:if d<=2 {"bold"}else{"regular"})
   })
 }
 set footnote(numbering:"1")
 set footnote.entry(separator:line(length:108pt,stroke:.55pt),gap:4pt,clearance:9pt)
 show footnote.entry:set text(font:zh-serif,size:8pt,top-edge:8pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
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
 set figure.caption(separator:h(.7em))
 show figure.caption:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 let labels=(("目的","Purposes","purpose"),("方法","Methods","methods"),("结果","Findings","findings"),("结论","Conclusions","conclusions"))
 let summary(english:false)={
   let prefix=if english {[Abstract: ]}else{[摘要：]}
   let fields=labels.map(r=>{
     let key=r.last()+(if english {"_en"}else{""})
     let v=val(key)
     if has(v) {[#strong(if english {[\[#r.at(1)\] ]}else{[［#r.first()］]})#v]}else{none}
   }).filter(x=>x!=none)
   let fallback=slots.at(if english {"abstract-en"}else{"abstract"},default:none)
   let copy=if fields.len()==4 {fields.join(h(.45em))}else{fallback}
   if has(copy) {row(prefix,copy,english:english,size:9pt,below:0pt)}
 }
 let note-panel={
   if named {
     let ci=if cor==none {[]}else{[#cor.name#if has(get(cor,"email")) [，E-mail: #cor.email]]}
     let fb=if has(val("first_author_bio")) {val("first_author_bio")}else{slots.at("biography",default:none)}
     let nf=(("基金项目",val("funding")),("作者简介",fb),("通信作者",ci)).filter(r=>has(r.last()))
     if nf.len()>0 {block(width:100%,{
       set par(first-line-indent:0pt,leading:2.5pt,spacing:2.5pt)
       line(length:108pt,stroke:.55pt);v(3pt)
       for kv in nf {block(width:100%,above:0pt,below:0pt,tx(8pt,[#strong[#kv.first()：]#kv.last()]))}
     })}
   }
 }
 place(top,scope:"parent",float:true,clearance:0pt,{
   set par(first-line-indent:0pt)
   centerline(tx(22pt,meta.title,font:zh-serif,weight:"bold"),below:13pt)
   byline()
   block(width:100%,inset:(x:56pt),breakable:true,above:6pt,below:3pt,{
     summary()
     if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),size:9pt,below:0pt)}
   })
   if has(val("title_en")) {centerline(tx(15pt,val("title_en"),font:latin-serif,weight:"bold"),above:8pt,below:9pt)}
   byline(english:true)
   block(width:100%,inset:(x:37pt),breakable:true,above:3pt,below:13pt,{
     summary(english:true)
     if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true,size:9pt,below:0pt)}
   })
 })
 if note-panel!=[] {place(bottom,scope:"parent",float:true,clearance:9pt,note-panel)}
 {
   slots.body
   if named and has(slots.at("acknowledgements",default:none)) {slots.acknowledgements}
   if slots.at("bibliography",default:none) not in (none,[],[ ]) {
     block(sticky:true,above:7.5pt,below:4.5pt,tx(12pt,[参考文献：],font:zh-sans,weight:"bold"))
     set text(size:9pt,top-edge:9pt,bottom-edge:0pt)
     render-bib(slots.at("bib_manual", default: none),leading:3.2pt,entry-spacing:3.2pt)
     oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:3.2pt,entry-spacing:3.2pt)
   }
   let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附录 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附录]}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
   if "appendix" in slots {render-appendix(slots.appendix)}
 }
}
