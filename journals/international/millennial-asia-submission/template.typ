#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","complete","title","cover","undertaking")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set smartquote(quotes:(double:("‘","’"),single:("“","”")))
  let lead=15.6pt
  set par(first-line-indent:(amount:.5in,all:true),leading:lead,spacing:lead,justify:false)
  show quote.where(block:true):set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:1):set par(first-line-indent:0pt)
  show heading.where(level:2):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:2):set par(first-line-indent:0pt)
  show heading.where(level:3):set block(width:100%,above:24pt,below:lead,sticky:true)
  show heading.where(level:3):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):it=>[#strong[#it.body.]#h(0.3em)]
  show heading.where(level:5):it=>[#strong[#emph[#it.body.]]#h(0.3em)]
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:it=>context{
    if it.kind in (table,image){
      block(width:100%,sticky:true,align(left,[#strong[#it.supplement #it.counter.display(it.numbering)]#linebreak()#emph(it.body)]))
    }else{it}
  }

  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  show footnote.entry:set text(size:10pt,top-edge:1em,bottom-edge:0pt)
  show footnote.entry:set par(leading:3.8pt,spacing:3.8pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  set footnote.entry(gap:4pt)
  show image.where(alt:none):set image(alt:"Description not supplied.")
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,align(left,strong(meta.title)))}
  let identity()=if named{
    set par(first-line-indent:0pt)
    for (i,a) in people.enumerate(){
      let units=a.affiliation_list.map(u=>u.name).filter(has).dedup()
      block([#strong(a.name)#if units.len()>0{[, #units.join("; ")]}])
      let author-position=(a.at("department",default:""),a.at("address",default:""),a.at("location",default:""),a.at("note",default:"")).filter(has)
      if author-position.len()>0{block(author-position.join("; "))}
      let contacts=("email","phone","fax","orcid").map(k=>a.at(k,default:"")).filter(has).dedup()
      if contacts.len()>0{block(contacts.join("; "))}
      if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}
    }
    section("Author note","author-note")
    if present("present-address"){section("Additional present address details","present-address")}
    let a=people.find(p=>p.at("corresponding",default:false) and has(p.at("email",default:"")))
    if a==none{a=people.find(p=>has(p.at("email",default:"")))}
    if a!=none{block([Correspondence: #a.name, #a.email#if has(a.at("phone",default:"")){[, #a.phone]}#if has(a.at("address",default:"")){[, #a.address]}])}
  }
  let abstract()={
    let parts=(("Purpose","abstract-purpose"),("Findings","abstract-findings"),("Conclusions","abstract-conclusions"))
    if present("abstract") or parts.any(x=>present(x.last())){
      block(width:100%,sticky:true,align(center,strong[Abstract]))
      if present("abstract"){set par(first-line-indent:0pt);s("abstract");parbreak()}
      for (label,k) in parts{if present(k){block(width:100%,[#strong(label): #s(k)])}}
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("word_count")){block([Word count: #g("word_count")])}
  }
  let decls()=if named{
    section("Acknowledgments","acknowledgements")
    section("Author contributions","author-contributions")
    heading(numbering:none)[Statements and Declarations]
    for (label,key) in (("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
      heading(level:2,numbering:none,label)
      if present(key){s(key)}
      else if key=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
      else if key=="funding" and g("funding_status")=="none"{[The author(s) received no specific funding for this research.]}
      else{[Not applicable]}
      parbreak()
    }
    section("AI disclosure","ai-use")
    section("Permissions","permissions")
  }
  let refs()=if present("bibliography") or present("bib_manual"){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if present("appendix"){
    let material=s("appendix")
    let pieces=if material.has("children"){material.children}else{(material,)}
    let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    let n=calc.max(1,starts.len())
    for i in range(n){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      if i==0 and starts.len()>0{pieces.slice(0,starts.first()).join()}
      if starts.len()>0{
        let old=pieces.at(starts.at(i))
        let new=heading(numbering:none,level:1,supplement:[Appendix],[Appendix#if n>1{[ #letter]}])
        let label=old.at("label",default:none)
        if label==none{new}else{[#new#label]}
        block(width:100%,align(center,strong(old.body)))
      }else{heading(numbering:none,level:1)[Appendix]}
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:x=>[#letter#x])
        set math.equation(numbering:x=>[(#letter#x)])
        let body=if starts.len()>0{pieces.slice(starts.at(i)+1,starts.at(i+1,default:pieces.len())).join()}else{material}
        oni-run-in-headings(body)
      }
    }
  }
  let note-counter=counter("submission-endnote")
  set footnote.entry(separator:none)
  show footnote.entry:e=>context{
    if not query(<submission-endnote>).any(m=>m.value.origin==e.note.location()){e}
  }
  let endnotes()=context{
    let rows=query(<submission-endnote>).map(m=>m.value)
    if rows.len()>0 or present("notes"){
      heading(numbering:none)[Notes]
      for e in rows{block(width:100%,[#metadata(none)#label("submission-endnote-"+str(e.index))#super(str(e.index)) #e.body])}
      if present("notes"){s("notes")}
    }
  }
  if mode=="title"{title();identity();decls();return}
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode=="undertaking"{title();if named{identity();section("Submission undertaking","submission-undertaking")};return}
  if mode=="supplement"{heading(numbering:none)[Supplementary material];s("supplement");s("supplementary");return}
  title();identity();abstract()
  {
    show footnote:it=>context{
      note-counter.step()
      context{let i=note-counter.get().first();[#metadata((index:i,body:it.body,origin:it.location()))<submission-endnote>#link(label("submission-endnote-"+str(i)),super(str(i)))]}
    }
    oni-run-in-headings(s("body"));s("tables");s("figures");appendix()
  }
  if named{decls()}else{
    for (label,k) in (("Ethical considerations","ethics"),("Consent to participate","consent"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Data availability","data-availability"),("AI disclosure","ai-use")){section(label,k+"-blind")}
  }
  endnotes()
  refs()
  section("Additional figure captions","figure-legends");section("Additional table notes","table-legends")
  if mode=="complete"{
    section("Supplementary material","supplement");s("supplementary")
    if named{section("Cover letter","cover-letter");section("Submission undertaking","submission-undertaking")}
  }else{
    if present("supplement") or present("supplementary"){block([Supplementary material is supplied separately.])}
    if named and present("cover-letter"){block([Cover letter is supplied separately.])}
    if named and present("submission-undertaking"){block([The submission undertaking is supplied separately.])}
  }
}
