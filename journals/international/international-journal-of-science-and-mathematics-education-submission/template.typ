#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let leading=15.6pt
  let gap=15.6pt
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  let running=g("short_title")
  set page(paper:g("paper",d:"a4"),margin:1in,header-ascent:.5in,header:context{
    let anchors=query(<ijsme-main-start>)
    let p=if anchors.len()>0{here().page()-anchors.first().location().page()+1}else{counter(page).get().first()}
    if p>0{grid(columns:(1fr,auto),column-gutter:12pt,if has(running){upper(running)}else{[]},str(p))}
  },footer:none)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:leading,spacing:gap,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set par(first-line-indent:0pt)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:0pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(leading:1.8pt,spacing:4pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):set block(above:12pt,below:12pt)
  show raw.where(block:true):oni-raw-block
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("ijsme-endnote").step()
    context{let n=counter("ijsme-endnote").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ijsme-note>]}
  }
  let notes()=context{
    let ns=query(<ijsme-note>)
    if ns.len()>0 or available("endnotes"){
      heading(numbering:none)[Notes]
      for e in ns{block(width:100%,above:6pt,[#e.value.n. #e.value.body])}
      s("endnotes")
    }
  }
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if e.note.numbering!="1" and not query(<ijsme-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ijsme-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ijsme-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<ijsme-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
      block(width:100%,above:3pt,[#super(e.mark) #e.body])
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body)
    if not p.above{v(4pt,weak:true);p.captions}
    if p.note!=none{block(width:100%,above:4pt,p.note)}
    p.footnotes
  }else{oni-figure-layout(p)})
  let title-block(t:title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
    if authors.len()>0{
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        if units.len()>0{block(units.join("; "))}
        if a in selected or (selected.len()==0 and a==fallback){[Corresponding author];parbreak()}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Department","department"),("Location","location"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    sect("Group authorship","group-authorship")
    sect("Author note","author-note")
    sect("Contact details","contact-details")
    if has(g("correspondence_fax")){block([Fax: #g("correspondence_fax")])}
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    for (lab,k) in (("Funding","funding"),("Competing Interests","conflicts"),("Ethical Approval Statement","ethics")){
      heading(level:2,numbering:none,lab)
      s(if named{k}else{k+"-blind"})
      parbreak()
    }
    if named{
      sect("Declaration of originality","originality")
      sect("Consent to participate","consent-participate")
      sect("Consent for publication","consent-publication")
      sect("Author contributions","author-contributions")
      sect("Data availability","data-availability")
      sect("Use of generative AI","ai-declaration")
    }else{
      sect("Declaration of originality","originality-blind")
      sect("Data availability","data-availability-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
  }
  let private()={sect("Acknowledgments","acknowledgements");declarations()}
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      if available("abstract"){{set par(first-line-indent:0pt);s("abstract");parbreak()}}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[ #h(.5in)#emph[Keywords:] #meta.keywords_list.sorted().join(", ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:1.8pt,entry-spacing:1.8pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let appendix()={
    set par(first-line-indent:(amount:.5in,all:true),leading:1.8pt,spacing:3pt)
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{heading(numbering:none)[Appendix A];content}
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let coverpage()={
    if has(running){block([Running head: #running])}
    title-block()
    if named{author-details();private()}
  }
  let main-title()=if has(title){
    let note=s(if named{"source-note"}else{"source-note-blind"})
    block(width:100%,below:15.6pt,sticky:true,align(center,strong([#title#if has(note){footnote(numbering:_=>"*",note)}])))
  }
  if mode=="title" or mode=="statements"{
    set page(header:none,footer:none)
    coverpage()
  }
  else if mode=="cover"{
    set page(header:none,footer:none)
    title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}
  }
  else if mode=="supplement"{supplement();refs()}
  else{
    if named and (authors.len()>0 or ("author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration","originality").any(available)){
      {set page(header:none,footer:none);coverpage()}
      pagebreak(weak:true)
      counter(page).update(1)
    }
    [#metadata(none)<ijsme-main-start>]
    main-title()
    abstract()
    oni-run-in-headings(s("body"),levels:(4,5))
    sect("Tables","tables")
    sect("Figures","figures")
    if not named{declarations()}
    notes()
    refs()
    appendix()
    sect("Additional figure captions","figure-legends")
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
