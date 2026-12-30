#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let aff=authors.map(units).flatten().dedup()
  let section(k,title,required:false,level:1)=if has(s(k)) or required{heading(numbering:none,level:level,title);if has(s(k)){s(k)}}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[REFERENCES])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt,hanging-indent:18pt)}else{s("bib_manual")}
  }
  let title()=block(width:100%,sticky:true,above:0pt,below:12pt,text(weight:"bold",meta.title))
  let notice(t)=block(width:100%,above:8pt,text(style:"italic",t))
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:15pt,all:false),justify:false)
  set heading(numbering:(..nums)=>{
    let n=nums.pos()
    let p=("I","A","1","a").at(calc.min(n.len(),4)-1)
    numbering(p+".",n.last())
  })
  show heading:set par(first-line-indent:0pt)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:8pt,sticky:true)
  show heading.where(level:1):h=>context{
    if h.numbering==none{upper(h.body)}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #upper(h.body)]}
  }
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:4):it=>if it.numbering==none{it}else{context{emph([#numbering(it.numbering,..counter(heading).at(it.location())) #it.body. #h(.4em)])}}
  set math.equation(numbering:"(1)")
  set figure(placement:none,gap:7pt)
  show figure.where(kind:image):set figure(supplement:[Fig.],numbering:"1",placement:none)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"I",placement:none)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:8pt)
  show figure.caption:set text(size:12pt)
  set table(align:left+top,inset:(x:4pt,y:4pt),stroke:(x:none,y:.45pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt)
  set footnote.entry(clearance:8pt,gap:6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:4pt)
  show footnote.entry:it=>context{
    if not query(<jasa-note>).any(x=>x.value.loc==it.note.location()) and not query(<jasa-table-note>).any(x=>x.value.loc==it.note.location()){it}
  }
  let table-with-notes(body,id,note:none)={
    counter("jasa-table-note").update(0)
    context {
      {
        show footnote:f=>{
          counter("jasa-table-note").step()
          context{
            let mark=numbering("a",counter("jasa-table-note").get().first())
            [#super(mark)#metadata((id:id,mark:mark,loc:f.location(),body:f.body))<jasa-table-note>]
          }
        }
        body
      }
      if note!=none{block(note)}
      for item in query(<jasa-table-note>).filter(x=>x.value.id==id){
        block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])
      }
    }
  }
  show figure.where(kind:table):f=>context{
    let p=oni-parts(f)
    if p==none{return f}
    let body=table-with-notes(p.body,f.location(),note:p.note)
    block({set par(first-line-indent:0pt);oni-figure-layout((..p,body:body,note:none,footnotes:none))})
  }
  let front()={
    {
      set footnote(numbering:"a)")
      block(width:100%,sticky:true,below:12pt,strong([#meta.title#if named and has(s("title-note")){footnote(s("title-note"))}]))
      if named and authors.len()>0{
        block(width:100%,below:8pt,authors.map(a=>{
          a.name
          let u=units(a)
          if aff.len()>1 and u.len()>0{super(u.map(x=>str(aff.position(y=>y==x)+1)).join(","))}
          if a.at("corresponding",default:false) and has(a.at("email",default:"")){footnote([Email: #a.email])}
          if has(a.at("address",default:"")) and a.address not in u{footnote([Address: #a.address])}
          if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
          if has(a.at("note",default:"")){footnote(a.note)}
        }).join(", ",last:" and "))
        for (i,u) in aff.enumerate(){block(width:100%,below:5pt,[#if aff.len()>1{super(str(i+1))} #u])}
        for k in ("author-note","contact-details"){if has(s(k)){block(s(k))}}
      }
      if has(g("special_issue")){block([This paper is part of a special issue on #g("special_issue").])}
    }
    if has(meta.title) or authors.len()>0{pagebreak(weak:true)}
  }
  let endcounter=counter("jasa-endnote")
  let endnotes()=context{
    let ns=query(<jasa-note>).map(x=>x.value)
    if ns.len()>0 or has(s("notes")){
      heading(numbering:none,[ENDNOTES])
      for n in ns{block(width:100%,[#metadata(none)#label("jasa-note-"+str(n.index))#super(str(n.index)) #n.body])}
      if has(s("notes")){s("notes")}
    }
  }
  let appendices()=if has(s("appendix")){
    let ap=s("appendix")
    let pieces=ap.at("children",default:(ap,))
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let count=calc.max(1,starts.len())
    for i in range(count){
      let letter=numbering("A",i+1)
      let lo=if i==0{0}else{starts.at(i)}
      let hi=starts.at(i+1,default:pieces.len())
      counter(heading).update(0)
      counter(math.equation).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{numbering("1.",n.pos().last())},supplement:[Appendix])
        show heading.where(level:1):h=>block(width:100%,above:15.6pt,below:8pt,sticky:true,strong([APPENDIX#if count>1{[ #letter]}#if h.body!=[Appendix]{[: #upper(h.body)]}]))
        set math.equation(numbering:n=>[(#letter#n)])
        if starts.len()==0{heading(level:1)[Appendix]}
        oni-run-in-headings(pieces.slice(lo,hi).join(),levels:(4,))
      }
    }
  }
  if mode in ("cover-letter","response"){
    title()
    section(if mode=="cover-letter"{"cover-letter"}else{"response-to-reviewers"},if mode=="cover-letter"{[Cover letter]}else{[Response to reviewers]})
    return
  }
  if mode=="supplement"{
    title()
    section("supplementary",[SUPPLEMENTARY MATERIAL])
    refs()
    return
  }
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document")
  front()
  {
    show footnote:n=>context{
      endcounter.step()
      context{
        let k=endcounter.get().first()
        [#metadata((index:k,loc:n.location(),body:n.body))<jasa-note>#link(label("jasa-note-"+str(k)),super(str(k)))]
      }
    }
    section("abstract",[ABSTRACT])
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
    if g("include_contents",d:false) and g("article_type") in ("review","tutorial"){outline(title:[CONTENTS],depth:2)}
    oni-run-in-headings(s("body"),levels:(4,))
    section("conclusion",[CONCLUSION])
    section("supplementary-material",[SUPPLEMENTARY MATERIAL])
    if has(s("supplementary")) and not has(s("supplementary-material")){notice([Supplementary material is supplied separately.])}
    section("acknowledgements",[ACKNOWLEDGMENTS])
    section("funding",[FUNDING])
    heading(numbering:none,[AUTHOR DECLARATIONS])
    section(if named{"competing-interests"}else{"anonymous-competing-interests"},[Conflict of Interest],required:true,level:2)
    section(if named{"ethics-approval"}else{"ethics-approval-blind"},[Ethics Approval],level:2)
    section("author-contributions",[Author Contributions],level:2)
    section(if named{"ai-declaration"}else{"ai-declaration-blind"},[AI Disclosure],level:2)
    section(if named{"data-availability"}else{"data-availability-blind"},[DATA AVAILABILITY],required:true)
    appendices()
  }
  endnotes()
  refs()
  for (k,h) in (("supplementary",[Supplementary material]),("cover-letter",[Cover letter]),("response-to-reviewers",[Response to reviewers])){
    if has(s(k)){
      if mode=="complete"{pagebreak(weak:true);section(k,h)}else if k!="supplementary"{notice([#h is supplied separately.])}
    }
  }
}
