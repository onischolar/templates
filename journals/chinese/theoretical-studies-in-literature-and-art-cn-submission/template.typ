#import "/__oni__/bib.typ": render-bib
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta:(:),slots:(:))={
  // Notes in the front matter remain readable without relying on page-bottom
  // placement inside a floating full-width block.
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

 show: oni-academic-defaults
 set page(paper:"a4",margin:25.4mm,header:none,footer:none,numbering:none)
 show footnote.entry: _=>[]
 set footnote.entry(separator:none)
 set text(font:zh-serif,size:12pt,top-edge:12pt,bottom-edge:0pt,lang:"zh")
 set par(first-line-indent:(amount:2em,all:true),leading:8pt,spacing:8pt,justify:true)
 let ok(x)=x!=none and x!="" and x!=[]
 let m(k)=meta.at(k,default:none)
 let s(k)=slots.at(k,default:[])
 let p(l,b)=if ok(b){[#l#b];parbreak()}
 let centerline(b,size:12pt,face:zh-serif,bold:false,above:7pt,below:7pt)=if ok(b){
  block(width:100%,sticky:true,above:above,below:below,{
   set par(first-line-indent:0pt,justify:false)
   align(center,text(font:face,size:size,weight:if bold{"bold"}else{"regular"},b))
  })
 }
 let title-zh()=centerline(meta.title,size:16pt,bold:true)
 let title-en()=centerline(m("title_en"),size:14pt,face:latin-serif,bold:true)
 let zh-summary()={
  set par(first-line-indent:0pt)
  p([摘要：],s("abstract"))
  p([关键词：],meta.keywords_list.join("；"))
 }
 let en-summary()={
  set text(font:latin-serif,lang:"en")
  set par(first-line-indent:0pt)
  p([Abstract: ],s("abstract-en"))
  p([Keywords: ],meta.keywords_en_list.join("; "))
 }
 let authors=if meta.is_blind{()}else{meta.authors}
 set document(title:meta.title,author:authors.map(x=>x.name))
 let au(x)=x.affiliation_list.filter(u=>ok(u.name))
 let units=authors.map(x=>au(x).map(u=>u.name)).flatten().dedup()
 let n(u)=units.position(k=>k==u)+1
 let enname(u)={
  let v=authors.map(au).flatten().find(x=>x.name==u and ok(x.at("name_en",default:none)))
  if v!=none{v.name_en}
 }
 let amark(x,en:false)=if units.len()>1{
  let v=au(x).map(u=>u.name).dedup().filter(u=>not en or enname(u)!=none)
  if v.len()>0{super(v.map(u=>str(n(u))).join(","))}
 }
 if authors.len()>0 or (not meta.is_blind and (("author_bio","author_bio_en","contact","contact_en","funding","funding_en").any(k=>ok(m(k))) or ok(s("acknowledgements")))){
  title-zh()
  {
   set par(first-line-indent:0pt)
   p([作者姓名：],authors.filter(x=>ok(x.name)).map(x=>[#x.name#amark(x)]).join("；"))
   p([工作单位：],units.map(u=>[#if units.len()>1{super(str(n(u)))}#u]).join("；"))
  }
  zh-summary()
  {
   set par(first-line-indent:0pt)
   p([作者简介：],m("author_bio"))
   p([通信地址：],m("contact"))
   let mails=authors.map(a=>a.at("email",default:none)).filter(ok).dedup()
   p([电子邮箱：],mails.join("；"))
   p([资助项目：],m("funding"))
   p([致谢：],s("acknowledgements"))
  }
  title-en()
  {
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt)
   let en-authors=authors.filter(a=>ok(a.at("name_en",default:none)))
   p([Authors: ],en-authors.map(a=>[#a.name_en#amark(a,en:true)]).join("; "))
   let active=en-authors.map(x=>au(x).map(u=>u.name)).flatten().dedup()
   p([Affiliations: ],units.filter(u=>u in active and enname(u)!=none).map(u=>[#if units.len()>1{super(str(n(u)))}#enname(u)]).join("; "))
  }
  en-summary()
  {
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt)
   p([Author biography: ],m("author_bio_en"))
   p([Correspondence: ],m("contact_en"))
   p([Funding: ],m("funding_en"))
  }
  pagebreak(weak:true)
 }
 title-zh()
 zh-summary()
 title-en()
 en-summary()
 set heading(numbering:(..a)=>numbering(("一、","（一）","1.","（1）").at(calc.min(a.pos().len()-1,3)),a.pos().last()))
 show heading:h=>block(width:100%,above:12pt,below:8pt,sticky:true,{
  set par(first-line-indent:0pt,justify:false)
  text(weight:"bold",h)
 })
 let seq=counter("tsla-note")
 let tag(i)=numbering("①",i)
 let tip(which,i)=label("tsla-"+which+"-"+str(i))
 {
  show footnote:v=>{
   seq.step()
   context {
    let i=seq.get().first()
    [#metadata((i,v.body)) <tsla-note>#metadata(none)#tip("mark",i)#link(tip("note",i),super(tag(i)))]
   }
  }
  slots.body
  if ok(s("appendix")){{
      let ap-content=s("appendix")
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
 let en-lines(k)={
  let v=m(k)
  if ok(v){
   set text(font:latin-serif,lang:"en")
   set par(first-line-indent:0pt,hanging-indent:1.3em)
   for line in v.split("\n").filter(x=>x!=""){par(line)}
  }
 }
 context {
  let notes=query(<tsla-note>)
  if notes.len()>0 or ok(m("notes_en")){
   centerline([注释#text(font:latin-serif)[\[Notes\]]])
   set par(first-line-indent:0pt,hanging-indent:1.3em,leading:12pt,spacing:12pt)
   for note in notes{
    let (i,body)=note.value
    par([#metadata(none)#tip("note",i)#link(tip("mark",i),tag(i))#h(.4em)#body])
   }
   en-lines("notes_en")
  }
 }
 if (slots.bibliography not in (none,[])) or ok(m("works_cited_en")){
  centerline([引用作品#text(font:latin-serif)[\[Works Cited\]]])
  {
   set par(first-line-indent:0pt)
   render-bib((slots.at("bib_manual", default: none)), leading: 8pt, entry-spacing: 8pt, hanging-indent: 18pt);if slots.bib_entries.len()>0{oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:18pt,leading:8pt,entry-spacing:8pt)}
  }
  en-lines("works_cited_en")
 }
}
