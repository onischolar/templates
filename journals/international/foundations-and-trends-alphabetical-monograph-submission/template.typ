#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let a=if named{meta.authors}else{()}
  let part=g("document_part",d:"main")
  let units(u)=u.affiliation_list.map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.name}).filter(has).dedup()
  let aff=a.map(units).flatten().dedup()
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:a.map(x=>x.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center,header:if has(g("running_title")){align(right,text(size:9pt,g("running_title")))}else{none})
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:5pt,spacing:7pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:14pt,below:8pt,sticky:true)
  show heading.where(level:1):set text(size:18pt)
  show heading.where(level:2):set text(size:14pt,style:"italic",weight:"medium")
  show heading.where(level:3):set text(size:12pt,style:"italic",weight:"medium")
  show heading.where(level:4):set text(size:12pt,style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(numbering:"I")
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  show table:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  set table(inset:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:3pt,spacing:3pt)
  let sec(title,v)=if has(v){heading(numbering:none,outlined:false,title);v}
  let front()={
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    block(width:100%,below:14pt,text(size:20pt,weight:"bold",meta.title))
    if a.len()>0{
      block(width:100%,below:6pt,text(size:12pt,weight:"bold",a.map(x=>{
        let m=units(x).map(y=>str(aff.position(z=>z==y)+1)).join(",")
        [#x.name#if has(m){super(m)}#if x.at("corresponding",default:false){super("*")}]
      }).join(", ",last:" and ")))
      for (i,u) in aff.enumerate(){block(text(size:11pt,[#super(str(i+1)) #u]))}
      for x in a{
        for (k, lab) in (("email","Email"),("present_address","Present address"),("address","Postal address"),("note","Author note"),("orcid","ORCID")){
          let v=x.at(k,default:"")
          if has(v) and v not in units(x){block(text(size:10pt,[#x.name — #lab: #v]))}
        }
      }
      for k in ("author-note","present-address","contact-details"){if has(s(k)){s(k)}}
    }
  }
  let abstract()={
    let fields=(("purpose","Purpose"),("design","Design/methodology/approach"),("findings","Findings"),("originality","Originality"),("research_implications","Research limitations/implications"),("practical_implications","Practical implications"),("social_implications","Social implications"))
    if has(s("abstract")) or fields.any(x=>has(g(x.first()))) or g("abstract_format",d:"structured")=="structured"{
      heading(numbering:none,outlined:false)[Abstract]
      for (i,(k,label)) in fields.enumerate(){
        if has(g(k)) or (i < 4 and g("abstract_format",d:"structured")=="structured"){
          block(width:100%,below:5pt,[#strong(label): #g(k)])
        }
      }
      if has(s("abstract")){s("abstract")}
    }
    if meta.keywords_list.len()>0{block(above:8pt,[*Keywords:* #meta.keywords_list.join("; ")])}
    if has(g("subject_codes")){block([*Subject codes:* #g("subject_codes")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:4pt,entry-spacing:4pt,hanging-indent:.25in)}
    else{s("bib_manual")}
  }
  let has-headings(v)=if v.func()==heading{true}else if v.has("children"){v.children.any(has-headings)}else{false}
  let note-count=counter("fnt-endnote")
  show footnote.entry:e=>context{if not query(<fnt-note>).any(x=>x.value.loc==e.note.location()) and not query(<fnt-source-footnote>).any(x=>x.value==e.note.location()) and not query(<fnt-tabnote>).any(x=>x.value.loc==e.note.location()){e}}
  let body-notes(v)={
    show footnote:n=>context{
      note-count.step()
      context{
        let i=note-count.get().first()
        [#metadata((i:i,body:n.body,loc:n.location()))<fnt-note>#link(label("fnt-note-"+str(i)),super([\[#i\]]))]
      }
    }
    v
  }
  let notes()=context{
    let rows=query(<fnt-note>).map(m=>m.value)
    if rows.len()>0{
      heading(numbering:none,outlined:false)[Notes]
      for row in rows{block([#metadata(none)#label("fnt-note-"+str(row.i))#[\[#row.i\]] #row.body])}
    }
    sec([Additional Notes],s("notes"))
  }
  let capture(v,source-only:false)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:table)).at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,body:body,title:title,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<fnt-table>])
      if not source-only{block(align(center,[Insert Table #n here; table is supplied separately.]))}
    }
    show table:t=>pdf.artifact([
      #metadata((n:none,body:t,title:none,note:none,translated:none,footnotes:none))<fnt-table>
      #if not source-only{block([An unnumbered table is supplied separately.])}
    ])
    if source-only{
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(figure.where(kind:image)).or(pagebreak):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<fnt-source-footnote>])}
      pdf.artifact(v)
    }else{v}
  }
  let table-body(v)=context{
    let start=here()
    counter("fnt-tabnote").update(0)
    {
      show footnote:f=>{counter("fnt-tabnote").step();context{let n=numbering("a",counter("fnt-tabnote").get().first());[#super(n)#metadata((n:n,body:f.body,loc:f.location()))<fnt-tabnote>]}}
      v
    }
    context{for row in query(selector(<fnt-tabnote>).after(start).before(here())){block([#super(row.value.n) #row.value.body])}}
  }
  let tables()=context{
    let items=query(<fnt-table>).map(m=>m.value)
    for (i,row) in items.enumerate(){
      if i>0{pagebreak(weak:true)}
      if row.n!=none or has(row.title){block(sticky:true,[#strong[Table #row.n.] #row.title])}
      if has(row.translated){block(row.translated)}
      table-body(row.body)
      if has(row.note){block(row.note)}
      if has(row.footnotes){row.footnotes}
    }
  }
  let author-details()=if named{sec([Acknowledgements],s("acknowledgements"));sec([Author Biographies],s("author-biography"))}
  let proposal-list(v)={
    if v.func()==heading{
      block(width:100%,inset:(left:(v.depth - 1)*12pt),v.body)
    }else if v.has("children"){
      for e in v.children{proposal-list(e)}
    }
  }
  if part=="author-details"{front();author-details();return}
  if part=="cover-letter"{front();sec([Motivation Letter],if named{s("cover-letter")}else{none});return}
  if part=="supplement"{front();sec([Supplementary Material],s("supplementary"));refs();return}
  let appendix()=if has(s("appendix")){
    pagebreak(weak:true)
    let d=s("appendix")
    let ps=if d.has("children"){d.children}else{(d,)}
    let cuts=range(ps.len()).filter(i=>ps.at(i).func()==heading and ps.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      if i>0{pagebreak(weak:true)}
      let letter=numbering("A",i+1)
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,above:14pt,below:8pt,sticky:true,text(size:18pt,weight:"bold",[Appendix #letter. #h.body]))
        show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
        show figure.where(kind:image):set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        ps.slice(if i==0{0}else{cuts.at(i)},cuts.at(i+1,default:ps.len())).join()
      }
    }
  }
  if part=="tables"{
    set footnote.entry(separator:none)
    capture({abstract();s("preface");s("notation");slots.body;s("tables");s("figures");appendix()},source-only:true)
    tables();return
  }
  front()
  if part=="proposal"{body-notes(abstract())}else{body-notes(capture(abstract()))}
  if part=="proposal"{
    heading(numbering:none,outlined:false)[Proposed Contents]
    if has(s("proposal-outline")){s("proposal-outline")}else{proposal-list(slots.body)}
    notes();refs()
    if named and has(s("cover-letter")){block(emph[Motivation letter is supplied separately.])}
    return
  }
  let contents=has-headings(slots.body) or has(s("appendix"))
  if contents{
    pagebreak(weak:true)
    outline(title:[Contents],indent:auto)
  }
  if has(s("proposal-outline")){
    if part=="complete"{sec([Proposed Contents],s("proposal-outline"))}
    else{block(emph[The proposed contents are provided in the initial proposal.])}
  }
  for (k,label) in (("preface",[Preface]),("notation",[Notation])){
    if has(s(k)){pagebreak(weak:true);heading(numbering:none,label);body-notes(capture(s(k)))}
  }
  if has(slots.body) or has(s("tables")) or has(s("figures")){
    if contents or has(s("preface")) or has(s("notation")){pagebreak(weak:true)}
    {
      show heading.where(level:1):h=>{pagebreak(weak:true);h}
      body-notes(capture({slots.body;s("tables");s("figures")}))
    }
  }
  if named{
    if part=="complete"{author-details()}
    else if has(s("acknowledgements")) or has(s("author-biography")){block(emph[Acknowledgements and author biographies are supplied separately.])}
    sec([Funding],s("funding"))
    sec([Author Contributions],s("author-contributions"))
  }
  sec([Competing Interests],safe("competing-interests"))
  sec([Data Availability],safe("data-availability"))
  sec([AI Disclosure],safe("ai-declaration"))
  heading(numbering:none,outlined:false)[Originality Declaration]
  if has(s("originality-declaration")){s("originality-declaration")}
  sec([Ethics Statement],safe("ethics-statement"))
  sec([Consent to Participate],safe("consent-participate"))
  body-notes(capture(appendix()))
  notes()
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  if part=="complete"{
    context{if query(<fnt-table>).len()>0{pagebreak(weak:true);heading(numbering:none,outlined:false)[Tables];tables()}}
    if has(s("supplementary")){pagebreak(weak:true);sec([Supplementary Material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Motivation Letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block(emph[Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block(emph[Motivation letter is supplied separately.])}
  }
}
