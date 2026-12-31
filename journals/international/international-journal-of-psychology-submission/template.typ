#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=g("document_part",d:"review-copy")
  let named=not meta.is_blind
  let authors=if named{g("authors",d:())}else{()}
  let title=g("title")
  set document(title:title,author:authors.map(a=>a.name))
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set page(paper:"a4",margin:1in,header:context{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false)
    let rt=g("short_title")
    if not has(rt){
      let short=""
      for w in str(title).split(" "){
        let candidate=if short==""{w}else{short+" "+w}
        if candidate.len()>50{break}
        short=candidate
      }
      rt=short
    }
    grid(columns:(1fr,auto),if has(rt){rt}else{[]},str(counter(page).get().first()))
  },footer:none)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<ijp-note>).any(m=>m.value.pos==e.note.location()) and not query(<ijp-table-note>).any(m=>m.value.origin==e.note.location()){e}
  show footnote.entry:set text(size:12pt)
  show figure.where(kind:table):f=>context{
    let owner=f.location()
    counter("ijp-table-note").update(0)
    {
      show footnote:n=>{
        counter("ijp-table-note").step()
        context{
          let i=counter("ijp-table-note").get().first()
          let mark=numbering("a",i)
          [#super(mark)#metadata((owner:owner,mark:mark,body:n.body,origin:n.location()))<ijp-table-note>]
        }
      }
      f
    }
    context for n in query(<ijp-table-note>).map(m=>m.value).filter(n=>n.owner==owner){
      block(width:100%,above:4pt,[#super(n.mark) #n.body])
    }
  }

  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let flow(x)={if has(x){oni-run-in-headings(x)}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let units=authors.map(aff).flatten().dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:12pt)
    for a in authors{
      block(strong(a.name))
      for u in aff(a){block(u)}
      if has(a.at("address",default:"")){block(a.address)}
      if has(a.at("orcid",default:"")){block([ORCID: #a.orcid])}
    }
    if has(g("short_title")){block([Running title: #g("short_title")])}
    let cor=authors.filter(a=>a.at("corresponding",default:false))
    if cor.len()==0{let x=authors.filter(a=>has(a.at("email",default:"")));if x.len()>0{cor=(x.first(),)}}
    for a in cor{
      block([Corresponding author: #a.name])
      for x in (a.at("address",default:""),a.at("email",default:""),a.at("phone",default:"")){if has(x){block(x)}}
    }
    for a in authors.filter(a=>a not in cor){
      if has(a.at("email",default:"")){block([#a.name: #a.email])}
    }
    for a in authors{if has(a.at("present_address",default:"")){block([Present address (#a.name): #a.present_address])}}
    sec("Contact details","contact-details")
    sec("Author note","author-note")
    sec("Author contributions","author-contributions")
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);flow(s("abstract"))}}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let safe(k,state,fallback)={
    let own=if named{s(k)}else{s(k+"-blind")}
    if has(own){own}
    else if g(state,d:"statement")=="none"{fallback}
    else if not named{[\[anonymized for review\]]}
  }
  let ethics()={
    if has(s("body")) or ("funding","funding-blind","ethics","ethics-blind","conflicts","conflicts-blind","consent-participate","consent-participate-blind").any(k=>has(s(k))){
      heading(numbering:none)[Ethical Compliance Section]
      heading(level:2,numbering:none)[Funding]
      flow(safe("funding","funding_state",[The authors have no funding to disclose.]))
      heading(level:2,numbering:none)[Compliance with Ethical Standards]
      flow(safe("ethics","ethics_state",[Not applicable.]))
      heading(level:2,numbering:none)[Conflicts of Interest]
      flow(safe("conflicts","conflict_state",[The authors declare they have no conflict of interest.]))
      let consent=if named{s("consent-participate")}else{s("consent-participate-blind")}
      if has(consent) or (not named and has(s("consent-participate"))){
        heading(level:2,numbering:none)[Informed Consent]
        flow(if has(consent){consent}else{[\[anonymized for review\]]})
      }
    }
    sec("AI use disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})
    if named{sec("Acknowledgments","acknowledgements")}
  }
  let source-body(x)={
    show footnote:f=>{
      counter("ijp-note").step()
      context{
        let n=counter("ijp-note").get().first()
        [#super(str(n))#metadata((n:n,pos:f.location(),body:f.body))<ijp-note>]
      }
    }
    flow(x)
  }
  let notes()=context{
    let entries=query(<ijp-note>)
    if entries.len()>0 or has(s("notes")){
      heading(numbering:none)[Endnotes]
      for n in entries{block(width:100%,[#super(str(n.value.n)) #n.value.body])}
      flow(s("notes"))
    }
  }
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}
      else{s("bib_manual")}
    }
  }
  let appendix()={
    let material=s("appendix")
    if has(material){
      let pieces=if material.has("children"){material.children}else{(material,)}
      let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      let count=calc.max(1,cuts.len())
      for i in range(count){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let end=cuts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>[#letter#n])
          set math.equation(numbering:n=>[(#letter#n)])
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter.]}else{[]})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  if mode=="title"{titleline();if named{ident()}}
  else if mode=="supplement"{titleline(t:[Supplemental File for Review]);titleline();flow(s("supplement"));appendix();refs()}
  else if mode=="cover"{titleline(t:[Cover letter]);titleline();if named{ident();flow(s("cover-letter"));sec("Original data access confirmation","data-access-confirmation")}}
  else{
    titleline()
    if named{ident();pagebreak(weak:true);titleline()}
    abstract()
    if has(s("body")){pagebreak(weak:true);titleline()}
    source-body({s("body");s("tables");s("figures")})
    ethics()
    refs()
    notes()
    if mode=="review-copy"{
      appendix()
      sec("Supporting information","supplement")
      if named{sec("Cover letter","cover-letter");sec("Original data access confirmation","data-access-confirmation")}
    }
  }
}
