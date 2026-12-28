#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Preserve any note supplied in the abstract as a parenthetical note;
  // the spanning abstract cannot retain a page-bottom footnote.
  let abstract-note(c, en:false) = {
    show footnote: note => if en {[(#note.body)]} else {[（#note.body）]}
    c
  }
  let contains-note(c) = if c in (none,[],[ ],"") {false}
    else if c.func() == footnote {true}
    else if c.has("children") {c.children.any(contains-note)}
    else if c.has("body") {contains-note(c.body)}
    else {false}
  let slots = slots
  for k in ("abstract","abstract-en") {
    let c = slots.at(k,default:none)
    if contains-note(c){slots.insert(k,abstract-note(c,en:k=="abstract-en"))}
  }

 let named=not meta.is_blind
 let authors=if named {meta.authors}else{()}
 let get(d,k)=d.at(k,default:none)
 let val(k)=get(meta,k)
 let has(x)=x!=none and x!="" and x!=[]
 let line(c,above:0pt,below:0pt,centered:false,sticky:false)=block(width:100%,above:above,below:below,breakable:true,sticky:sticky,if centered {align(center,c)}else{c})
 let txt(c,s:10.5pt,f:zh-serif,w:"regular")=text(font:f,size:s,top-edge:s,bottom-edge:0pt,weight:w,c)
 let row(k,v)=if has(v) {line([#strong(k)#v],below:4.5pt)}
 let seq(i)=numbering("①",i)
 show:oni-academic-defaults
 show footnote.entry:_=>[]
 set footnote.entry(separator:none)
 set document(title:meta.title,author:authors.map(a=>a.name))
 set page(paper:"a4",margin:25mm,header:none,footer:none,numbering:none)
 set text(font:zh-serif,size:10.5pt,top-edge:10.5pt,bottom-edge:0pt,lang:"zh",hyphenate:false)
 set par(first-line-indent:(amount:21pt,all:true),leading:6pt,spacing:6pt,justify:true)
 set heading(numbering:(..ns)=>{
   let levels=ns.pos()
   let i=levels.last()
   if levels.len()==1 {numbering("一、",i)}else if levels.len()==2 {numbering("（一）",i)}else if levels.len()==3 {numbering("1.",i)}else{numbering("（1）",i)}
 })
 show heading:hd=>context {
   let d=hd.at("depth",default:1)
   set par(first-line-indent:0pt)
   let t=txt([#if hd.numbering!=none {counter(heading).display(hd.numbering);h(.3em)}#hd.body],s:if d==1 {12pt}else{10.5pt},f:if d==1 {zh-sans}else{zh-serif},w:"bold")
   block(sticky:true,above:if d==1 {10pt}else{6pt},below:4.5pt,t)
 }
 set table(stroke:none,inset:(x:4pt,y:2.5pt))
 show table:set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
 show table:t=>{
   let h0=t.children.at(0,default:none)
   if h0!=none and h0.func()==table.header and not t.children.any(x=>x.func()==table.hline or x.func()==table.vline) {
     table(columns:t.columns,align:t.align,inset:t.inset,table.header(table.hline(stroke:.8pt),..h0.children,table.hline(stroke:.4pt)),..t.children.slice(1),table.hline(stroke:.8pt))
   }else{t}
 }
 show figure.where(kind:image):set figure(supplement:[图])
 show figure.where(kind:table):set figure(supplement:[表])
 show figure.where(kind:table):set figure.caption(position:top)
 set figure.caption(separator:h(.5em))
 show figure.caption:set par(first-line-indent:0pt,justify:false)
 show figure.caption:set align(center)
 {
   set par(first-line-indent:0pt,justify:false)
   line(txt(meta.title,s:16pt,f:zh-sans,w:"bold"),below:10pt,centered:true)
   row("摘要：",slots.at("abstract",default:none))
   if meta.keywords_list.len()>0 {row("关键词：",meta.keywords_list.join("；"))}
   {
     set text(font:latin-serif,lang:"en")
     if has(val("title_en")) {line(txt(val("title_en"),s:13pt,f:latin-serif,w:"bold"),above:8pt,below:7pt,centered:true)}
     row("Abstract: ",slots.at("abstract-en",default:none))
     if meta.keywords_en_list.len()>0 {row("Keywords: ",meta.keywords_en_list.join("; "))}
   }
 }
 v(8pt)
 {
   show footnote:n=>context {
     let i=query(selector(<yywz-note>).before(here(),inclusive:false)).len()+1
     [#metadata(n.body)<yywz-note>#super(link(label("yywz-note-"+str(i)),seq(i)))]
   }
   slots.body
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
   if "appendix" in slots {render-appendix(slots.appendix, bare:{line(txt([附录],s:12pt,f:zh-sans),above:10pt,below:5pt,sticky:true)})}
 }
 context {
   let notes=query(<yywz-note>)
   if notes.len()>0 {
     set par(first-line-indent:0pt,justify:false)
     line(txt([附注],s:11pt,f:zh-sans),above:11pt,below:5pt,sticky:true)
     for (i,r) in notes.enumerate() {
       [#line([#link(r.location(),seq(i+1))#h(.3em)#r.value],below:2pt)#label("yywz-note-"+str(i+1))]
     }
   }
 }
 if (slots.bibliography not in (none,[])) {
   set par(first-line-indent:0pt,justify:false)
   line(txt([参考文献],s:11pt,f:zh-sans),above:11pt,below:6pt,sticky:true)
   render-bib(slots.at("bib_manual", default: none));if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries)}
 }
 let info=("author_biography","correspondence_address","contact_postal_code","contact_phone","contact_email")
 if named and (authors.len()>0 or info.any(k=>has(val(k))) or has(slots.at("acknowledgements",default:none))) {
   pagebreak()
   set par(first-line-indent:0pt,justify:false)
   line(txt([作者简介],s:12pt,f:zh-sans),below:7pt,sticky:true)
   for a in authors {
     let units=a.at("affiliation_list",default:()).map(u=>get(u,"name")).filter(has).dedup()
     line([#strong(a.name)#if units.len()>0 {[：#units.join("；")]}],below:4.5pt)
   }
   if has(val("author_biography")) {line(val("author_biography"),below:4.5pt)}
   row("通讯地址：",val("correspondence_address"))
   row("邮政编码：",val("contact_postal_code"))
   row("联系电话：",val("contact_phone"))
   row("电子邮箱：",val("contact_email"))
   row("致谢：",slots.at("acknowledgements",default:none))
 }
}
