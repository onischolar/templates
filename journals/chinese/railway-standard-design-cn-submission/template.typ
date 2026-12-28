#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  let render-appendix(doc) = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { "附录 " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: [附录])
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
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
   let f=if english {latin-serif}else{zh-kai}
   let current=au.filter(a=>has(get(a,k)))
   let known=current.map(own).flatten().dedup()
   if current.len()>0 {
    let names=current.map(a=>{
     let ids=own(a).filter(u=>not english or has(en(u))).map(u=>str(no(u)))
     let signs=(if units.len()>1 {ids.join(",")}else{""})
     [#get(a,k)#if signs!="" {super(size:.58em,typographic:false,signs)}]
    })
    centerline(tx(if english {10.5pt}else{14pt},names.join(if english {", "}else{"，"}),font:f),below:if english {6pt}else{20.1pt})
    let rows=units.filter(u=>u in known and (not english or has(en(u)))).map(u=>[#if units.len()>1 {str(no(u));[. ]}#if english {en(u)}else{u}])
    if rows.len()>0 {centerline(tx(if english {9pt}else{10.5pt},if english {[(#rows.join([;#linebreak()]))]}else{[（#rows.join("；")）]},font:f),below:if english {8pt}else{19pt})}
   }
 }
 let row(k,v,english:false,size:9pt,below:4.5pt,face:zh-serif)=if has(v) {
   set par(first-line-indent:0pt,leading:14pt - size,spacing:14pt - size)
   block(width:100%,above:0pt,below:below,breakable:true,tx(size,[#text(font:if english {latin-serif}else{zh-sans},weight:if english {"bold"}else{"regular"},k)#v],font:if english {latin-serif}else{face}))
 }
 set document(title:meta.title,author:au.map(a=>a.name))
 set page(paper:"a4",columns:2,margin:(x:20mm,top:76.55pt,bottom:20mm),header-ascent:16%,header:none,footer:none,numbering:none)
 set text(font:(..latin-serif,..zh-serif).dedup(),size:10.5pt,lang:"zh",top-edge:10.5pt,bottom-edge:0pt,hyphenate:false)
 set par(justify:true,first-line-indent:(amount:21pt,all:true),leading:5.65pt,spacing:5.65pt)
 set heading(numbering:"1.1")
 show ref:r=>if r.element!=none and r.element.func()==math.equation and r.element.numbering!=none {link(r.target,context [式#numbering(r.element.numbering,..counter(math.equation).at(r.element.location()))])}else if r.element!=none and r.element.func()==heading and (r.element.numbering==none or r.element.body in ([引言],[引 言],[引　言])) {link(r.target,r.element.body)}else{r}
 show heading:it=>context {
   let d=it.at("depth",default:1)
   let first=query(heading).at(0,default:none)
   let intro=d==1 and first!=none and first.location()==it.location() and it.body in ([引言],[引 言],[引　言])
   if intro {counter(heading).update(0)}
   set par(first-line-indent:0pt)
   block(sticky:true,above:if d==1 {10pt}else{4pt},below:4pt,tx(if d==1 {12pt}else{10.5pt},[#if it.numbering!=none and not intro {counter(heading).display(it.numbering);h(1em)}#it.body],font:zh-strong,weight:"regular"))
 }
 set footnote(numbering:"1")
 set math.equation(numbering:"(1)")
 set footnote.entry(separator:line(length:90pt,stroke:.5pt),gap:2.5pt,clearance:6pt)
 show footnote.entry:set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
 show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
 let isn(n)=n.numbering!=none and numbering(n.numbering,1)==[]
 show footnote.entry:n=>if isn(n.note) {n.note.body}else{n}
 show raw:set text(font:mono-stack,size:.9em)
 show raw.where(block:true):set par(first-line-indent:0pt,justify:false,leading:.45em)
 show raw.where(block:true):oni-raw-block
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
   let tabled=cap.kind==table
   let pieces=cap.body.at("children",default:(cap.body,))
   let cut=pieces.position(x=>x.func()==linebreak or x.func()==parbreak)
   let zh=if cut==none {cap.body}else{pieces.slice(0,cut).join()}
   set par(first-line-indent:0pt,justify:false,leading:4.14pt,spacing:4.14pt)
   if cap.numbering!=none {
     tx(9pt,[#cap.supplement#context cap.counter.display(cap.numbering)#h(.55em)#zh],font:zh-sans)
   }else{tx(9pt,zh,font:zh-sans)}
   if cut!=none and cut + 1 < pieces.len() {
     linebreak()
     tx(9pt,[#if cap.numbering!=none {[#(if tabled {"Tab."}else{"Fig."})#context cap.counter.display(cap.numbering)#h(.55em)]}#pieces.slice(cut + 1).join()],font:latin-serif)
   }
 }))

 let byline-header=if named and au.len()>0 {
   if au.len()>3 {au.slice(0,3).map(a=>a.name).join("，")+"，等"}else{au.map(a=>a.name).join("，")}
 }else{""}
 set page(header:context {
   let p=counter(page).get().first()
   set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
   if p==1 {
     move(dy:31.8pt,stack(spacing:9pt,
       align(center,tx(9pt,[铁 道 标 准 设 计],font:zh-sans)),
       align(center,tx(7.5pt,[RAILWAY STANDARD DESIGN],font:latin-serif)),
       move(dy:-4.5pt,stack(spacing:.9pt,line(length:100%,stroke:.33pt),line(length:100%,stroke:.33pt)))))
   }else{
     let even=calc.rem(p,2)==0
     let ident=if byline-header!="" {[#byline-header — #meta.title]}else{meta.title}
     move(dy:9pt,stack(spacing:3.3pt,grid(columns:(25pt,1fr,25pt),align:(left,center,right),
        tx(9pt,if even {str(p)}else{[]}),
        tx(9pt,if even {[铁 道 标 准 设 计]}else{ident},font:zh-sans),
        tx(9pt,if even {[]}else{str(p)})),
        move(dy:1.3pt,line(length:100%,stroke:.45pt))))
   }
 })
 let section(k,size:12pt)=block(sticky:true,above:10pt,below:6pt,tx(size,k,font:zh-sans,weight:"regular"))
 let noteval(k)=if val(k)!=none {val(k)}else{""}
 let author-note(label,x)=if has(x) {row(label,x,size:9pt,below:2pt)}
 let engtitle=val("title_en")
 set columns(gutter:36pt)
 place(top,scope:"parent",float:true,clearance:0pt,block(width:100%,{
   set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
   v(74.45pt)
   centerline(tx(22pt,meta.title,font:zh-sans),below:if named and au.len()>0 {21.9pt}else{16pt})
   byline()
   pad(x:0pt,{
    row([摘要：],slots.at("abstract",default:none),below:3pt,face:zh-kai)
    if meta.keywords_list.len()>0 {row([关键词：],meta.keywords_list.join("；"),below:4pt,face:zh-kai)}
    if has(val("classification_code")) {row([中图分类号：],val("classification_code"),below:7pt)}
   })
   if has(engtitle) {centerline(tx(12pt,engtitle,font:latin-serif,weight:"bold"),above:12pt,below:9pt)}
   byline(english:true)
   pad(x:0pt,{
    row([Abstract: ],slots.at("abstract-en",default:none),english:true,below:4pt)
    if meta.keywords_en_list.len()>0 {row([Key words: ],meta.keywords_en_list.join("; "),english:true,below:5pt)}
   })
   if has(slots.at("abstract-en",default:none)) {v(6pt)}
 }))
   if named {
    let b=if has(noteval("first_author_biography")) {noteval("first_author_biography")}else{slots.at("biography",default:none)}
    let cb=noteval("corresponding_biography")
    let phone=noteval("author_phone")
    let emails=au.filter(a=>a.at("corresponding",default:false) and has(get(a,"email"))).map(a=>link("mailto:"+a.email,a.email))
    if has(noteval("funding")) or has(b) or has(cb) or has(phone) or emails.len()>0 {
      place(bottom,scope:"parent",float:true,clearance:6pt,block(width:100%,{
       line(length:90pt,stroke:.5pt)
       author-note([基金项目：],noteval("funding"))
       author-note([作者简介：],b)
       author-note([通信作者：],cb)
       author-note([联系电话：],phone)
       if emails.len()>0 {author-note([E-mail: ],emails.join("；"))}
      }))
    }
   }
 {
   slots.body
   if named and "acknowledgements" in slots {section[致谢];slots.acknowledgements}
   if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
     section[参考文献]
     set text(font:(..latin-serif,..zh-serif).dedup(),size:9pt,top-edge:9pt,bottom-edge:0pt)
     slots.at("bib_manual", default: none);oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:5pt,entry-spacing:5pt)
   }
   if "appendix" in slots {render-appendix(slots.appendix)}
 }
}
