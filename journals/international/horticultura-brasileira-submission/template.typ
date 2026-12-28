#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let local-note=counter("local-table-note")
  set footnote.entry(separator:[])
  show footnote.entry:e=>context{
    if not query(<local-note-origin>).any(m=>m.value==e.note.location()){e}
  }
  show: oni-figures.with(layout:p=>context{
    if p.number==none{oni-figure-layout(p)}
    else{
      let cap=block(width:100%,sticky:p.above,above:6pt,below:6pt,align(left,text(size:10pt,weight:"regular")[#p.number. #if p.title!=none{p.title}]))
      let titles={p.words;cap;if p.translated!=none{block(width:100%,p.translated)}}
      if p.kind==table{
        titles
        let origin=here()
        local-note.update(0)
        {
          show footnote:f=>context{
            local-note.step()
            context{
              let n=local-note.get().first()
              pdf.artifact([#metadata(f.location())<local-note-origin>])
              pdf.artifact([#metadata((origin:origin,n:n,body:f.body))<local-table-note>])
              super(str(n))
            }
          }
          p.body
        }
        for m in query(<local-table-note>).map(x=>x.value).filter(x=>x.origin==origin){
          block(width:100%,align(left,text(size:9pt)[#super(str(m.n)) #m.body]))
        }
      }else{p.body;titles}
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9pt,p.note)))}
      p.footnotes
    }
  })
  let has(v)=v not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let numbered=g("line_numbers",d:"on")=="on" and mode in ("main","complete")
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:(top:20mm,bottom:20mm,left:25mm,right:25mm),numbering:none)
  set text(font:("Times New Roman",)+latin-serif,lang:meta.lang_code,size:10pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,leading:10pt*(1.15*1.15-1),spacing:10pt*(1.15*1.15-1),first-line-indent:.75cm)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:5pt) if numbered
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(width:100%,above:8pt,below:2pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):h=>upper(h)
  show heading.where(level:2):set align(left)
  show heading.where(level:2):set text(size:10pt)
  show heading.where(level:3):set text(size:10pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)):set text(size:10pt)
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.caption:set align(left)
  show figure.caption:set text(size:10pt,weight:"regular")
  show figure.caption:set par(first-line-indent:0pt,leading:1.5pt,spacing:3pt)
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:1pt))
  show table:set par.line(numbering:none)
  show table.cell:set text(size:10pt)
  show table.cell:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:2pt,first-line-indent:0pt)
  show footnote.entry:set par.line(numbering:none)
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k)}
  let notice(t)=block(width:100%,text(style:"italic",t))
  let title-page()={
    block(width:100%,sticky:true,align(left,text(weight:"bold",size:16pt,meta.title)))
    if named{
      let un(a)=a.affiliation_list.map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
      let units=authors.map(un).flatten().dedup()
      block(width:100%,align(left,text(size:11pt)[#for (i,a) in authors.enumerate(){
        if i>0{[; ]}
        strong(a.name)
        let marks=un(a).map(u=>str(units.position(x=>x==u)+1))
        if marks.len()>0{super(marks.join(","))}
        if a.at("corresponding",default:false){[\*]}
      }]))
      for (i,u) in units.enumerate(){
        block(width:100%,text(size:9pt)[#super(str(i+1)) #u#let contacts=authors.filter(a=>u in un(a)).map(a=>a.at("email",default:"")).filter(has);#if contacts.len()>0{[, #contacts.join("; ")]}])
      }
      for a in authors{
        if un(a).len()==0 and has(a.at("email",default:"")){block(text(size:9pt,a.email))}
        if a.at("corresponding",default:false) and has(a.at("email",default:"")){block(text(size:9pt)[*Corresponding author:* #a.email])}
        
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:9pt,leading:2.9pt,entry-spacing:12pt,hanging-indent:.75cm)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let mat=s("appendix")
    let parts=if mat.has("children"){mat.children}else{(mat,)}
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      let letter=numbering("A",i+1)
      counter(math.equation).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      {
        set heading(numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")},supplement:[Appendix])
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        show heading.where(level:1):it=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #it.body]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        parts.slice(start,end).join()
      }
    }
  }
  let cover()={
    heading(numbering:none)[Cover letter]
    title-page()
    if has(g("article_type")){block([*Article type:* #g("article_type")])}
    if named{
      section("cover-letter",[Statement of relevance and originality])
      section("originality",[Originality declaration])
      section("author-approval",[Author approval])
      section("suggested-reviewers",[Suggested reviewers])
    }
  }
  if mode=="cover"{cover();return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplementary");appendix();refs();return}
  set page(header:context{set text(size:10pt);align(center,if counter(page).get().first()==1{g("article_type")}else{g("short_title")})},footer:context{set text(size:9pt);[Horticultura Brasileira #h(1fr)#counter(page).display("1")]}) if mode in ("main","complete")
  title-page()
  if has(s("abstract")){
    heading(numbering:none)[Abstract]
    {set text(size:9pt);set par(first-line-indent:0pt,leading:2.9pt);s("abstract")}
  }
  if meta.keywords_list.len()>0{block(width:100%,text(size:9pt)[*Keywords:* #meta.keywords_list.join("; ")])}
  {
    set par(first-line-indent:(amount:.75cm,all:true))
    show heading.where(level:1):h=>if h.body in ([Introduction],[INTRODUCTION],[Introdução],[INTRODUÇÃO],[Introducción],[INTRODUCCIÓN]){[]}else{upper(h)}
    s("body")
    s("tables")
    s("figures")
  }
  if named and (has(s("acknowledgements")) or has(s("funding"))){heading(numbering:none)[Acknowledgments];s("acknowledgements");s("funding")}
  section(if named{"ethics"}else{"anonymous-ethics"},[Ethics approval])
  for (l,key,blind) in (([Author contributions],"author-contributions","anonymous-author-contributions"),([Conflict of interest],"competing-interests","anonymous-competing-interests"),([Data availability],"data-availability","anonymous-data-availability"),([Declaration on the use of artificial intelligence technologies],"ai-use","anonymous-ai-declaration")){
    let v=s(if named{key}else{blind})
    if has(v) or has(s("body")){
      block(width:100%,above:4pt,below:4pt,[#strong(l): #if has(v){v}else{[Statement not provided.]}])
    }
  }
  if has(s("supplementary")) and mode!="complete"{notice([Select Supplementary material to export the additional material.])}
  refs()
  if named and authors.any(a=>has(a.at("orcid",default:""))){
    block(width:100%)[*Authors' ORCID*]
    for a in authors{if has(a.at("orcid",default:"")){block(width:100%)[#a.name — #a.orcid]}}
  }
  appendix()
  if mode=="complete"{section("supplementary",[Supplementary material]);if named and ("cover-letter","originality","author-approval","suggested-reviewers").any(k=>has(s(k))){pagebreak(weak:true);cover()}}
  else if named and ("cover-letter","originality","author-approval","suggested-reviewers").any(k=>has(s(k))){notice([The submission letter and author declarations are available in the Cover letter export.])}
}
