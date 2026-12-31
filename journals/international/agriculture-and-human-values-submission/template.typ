#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:0.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>emph([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt)
  set footnote(numbering:"1")
  show footnote:f=>if f.numbering!="1"{f}else{
    counter("ahv-endnote").step()
    context{let n=counter("ahv-endnote").get().first();[#super(str(n))#metadata((n:n,body:f.body))<ahv-note>]}
  }
  let notes()=context{
    let ns=query(<ahv-note>)
    if ns.len()>0 or available("endnotes"){
      heading(numbering:none)[Notes]
      for e in ns{block(width:100%,above:6pt,[#e.value.n. #e.value.body])}
      s("endnotes")
    }
  }
  show footnote.entry:e=>context{if e.note.numbering!="1" and not query(<ahv-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ahv-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ahv-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<ahv-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:12pt,weight:"bold",t)))}
  let named-title()=if has(title){block(width:100%,below:10pt,sticky:true,align(center,[#strong(title)#if named and available("title-note"){footnote(s("title-note"),numbering:n=>"*")}]))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details()={
    if authors.len()>0{block((research:"Research article",review:"Review article","field-report":"Field report",commentary:"Commentary","book-review":"Book review").at(g("article_type",d:"research"),default:"Research article"))}
    if has(g("running_title")){block([Suggested running head: #g("running_title")])}
    if authors.len()>0{
      for a in authors{
        block(width:100%,sticky:true,strong(a.name))
        let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
        let aff=(units+(a.at("department",default:""),a.at("location",default:""))).filter(has).dedup()
        if aff.len()>0{block(aff.join(", "))}
      }
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name])}
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x){block([#lab: #x])}
        }
      }
    }
    if has(g("correspondence_address")){block([Proof contact address: #g("correspondence_address")])}
    if has(g("telephone")){block([Proof contact telephone: #g("telephone")])}
    if has(g("correspondence_fax")){block([Proof contact fax: #g("correspondence_fax")])}
    if has(g("proof_email")){block([Proof contact e-mail: #g("proof_email")])}
    sect("Group authorship","group-authorship")
    sect("Author note","author-note")
    sect("Contact details","contact-details")
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      parbreak()
    }
    if meta.keywords_list.len()>0{block(width:100%,above:15.6pt,[#emph[Keywords:] #meta.keywords_list.sorted(key:lower).join("; ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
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
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:15.6pt,sticky:true,strong([Appendix #letter. #h.body]))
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
  let capture(body,kind:image)={
    show figure.where(kind:kind): f=>context{
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:kind)).at(f.location()))}
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ahv-artwork-export>])
      }
    }
    show figure.where(kind:if kind==image{table}else{image}):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<ahv-hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false,kind:image)=context{
    for (i,x) in query(<ahv-artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,align(left,[#strong[#x.supplement #x.n]#if x.title!=none{linebreak();emph(x.title)}]))}
      if kind==table{table-body(x.body)}
      if kind==image and not legends{align(center,x.body)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let deferred-mark(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<ahv-deferred>])
    block(width:100%,align(center,text(style:"italic",[Insert #f.supplement #n here.])))
  }
  let deferred(body)={
    show figure.where(kind:image):deferred-mark
    show figure.where(kind:table):deferred-mark
    body
  }
  let end-material()=context{
    let entries=query(<ahv-deferred>).map(m=>m.value)
    let images=entries.filter(x=>x.kind==image)
    if images.len()>0 or available("figure-legends"){
      pagebreak(weak:true)
      heading(numbering:none)[Figure captions]
      for x in images{
        block(width:100%,[#strong[#x.supplement #x.n]#if x.title!=none{linebreak();emph(x.title)}])
        if x.translated!=none{block(x.translated)}
        if x.note!=none{block(x.note)}
      }
      s("figure-legends")
    }
    for x in entries.filter(x=>x.kind==table){
      pagebreak(weak:true)
      block(width:100%,below:6pt,sticky:true,align(left,[#strong[#x.supplement #x.n]#if x.title!=none{linebreak();emph(x.title)}]))
      table-body(x.body)
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
    for x in images{
      pagebreak(weak:true)
      block(width:100%,sticky:true,[#strong[#x.supplement #x.n]])
      align(center,x.body)
      x.footnotes
    }
  }
  if mode=="title"{named-title();if named{author-details();sect("Acknowledgments","acknowledgements");sect("Funding","funding")};abstract()}
  else if mode=="biography"{if named{title-block(t:[Author biographies]);s("author-biography")}}
  else if mode in ("figures","captions","tables"){
    show footnote.entry:e=>context{if not query(<ahv-hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{sect("Additional figure captions","figure-legends")}
    let kind=if mode=="tables"{table}else{image}
    capture({s("body");s("tables");s("figures");appendix()},kind:kind)
    artwork(legends:mode=="captions",kind:kind)
  }
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    if named{named-title()}else{title-block()}
    if named and (authors.len()>0 or ("group-authorship","author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available)){
      author-details()
      if available("body") or available("abstract"){pagebreak(weak:true);counter(footnote).update(0);title-block()}
    }
    if named or mode=="complete"{abstract()}
    if named and available("abstract") and available("body"){pagebreak(weak:true);title-block()}
    deferred({oni-run-in-headings(s("body"),levels:(4,5));s("tables");s("figures");appendix()})
    if named and ("conflicts","ethics","consent-participate","consent-publication","author-contributions","ai-declaration").any(available){
      heading(numbering:none)[Declarations]
      sect("Competing interests","conflicts")
      sect("Ethics approval","ethics")
      sect("Consent to participate","consent-participate")
      sect("Consent to publication","consent-publication")
      sect("Author contributions","author-contributions")
      sect("Use of generative AI","ai-declaration")
    }
    if named{sect("Data availability","data-availability")}
    else{
      sect("Data availability","data-availability-blind")
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    if named{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
    sect("Abbreviations","abbreviations")
    notes()
    refs()
    end-material()
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Author biographies","author-biography");sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
