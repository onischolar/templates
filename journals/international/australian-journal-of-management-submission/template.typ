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
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:"1.1")
  show heading:h=>context block(width:100%,above:24pt,below:15.6pt,sticky:true,align(left,[
    #if h.numbering!=none{numbering(h.numbering,..counter(heading).at(h.location()));[ ]}
    #if h.level==1{strong(h.body)}else if h.level==2{strong(emph(h.body))}else{text(weight:"regular",style:"italic",h.body)}
  ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);linebreak()}
    emph(c.body)
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:10pt,spacing:10pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context if not query(<aph-note>).any(m=>m.value.pos==e.note.location()) and not query(<aph-table-note>).any(m=>m.value.pos==e.note.location()){e}
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let flow(x)={if has(x){x}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:12pt)
    for a in authors{
      block(strong(a.name))
      if has(a.at("present_address",default:"")){block([Present address: #a.present_address])}
      for u in aff(a){block(u)}
      let fields=(a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if not authors.any(a=>a.at("corresponding",default:false)){
      let email-auth=authors.filter(a=>has(a.at("email",default:"")))
      if email-auth.len()>0{block([Corresponding author: #email-auth.first().name])}
    }
    if has(g("correspondence_address")){block([Postal address: #g("correspondence_address")])}
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let declarations()={
    if named{
      sec("Acknowledgments","acknowledgements")
      sec("Author contributions","author-contributions")
      heading(numbering:none)[Statements and Declarations]
      for (label,key) in (("Ethical considerations","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Declaration of conflicting interest","conflicts"),("Funding statement","funding"),("Data availability","data-availability")){
        heading(level:2,numbering:none,label)
        if has(s(key)){flow(s(key))}
        else if key=="conflicts" and g("conflict_status")=="none"{[The author(s) declared no potential conflicts of interest with respect to the research, authorship, and/or publication of this article.]}
        else{[Not applicable]}
        parbreak()
      }
      sec("Prior use of data","prior-data")
      sec("Permissions","permissions")
      if has(s("ai-declaration")){sec("AI use disclosure","ai-declaration")}
      sec("Author biographies","author-biography")
    }
  }
  let abstract()={
    let fields=("abstract-introduction","abstract-methods","abstract-results","abstract-conclusion")
    if has(s("abstract")) or fields.any(k=>has(s(k))){
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        let parts=fields.map(s).filter(has)
        if has(s("abstract")){parts.insert(0,s("abstract"))}
        if parts.len()>0{parts.join([ ])}
      }
    }
    if has(g("trial_registration")){block([Trial registration: #g("trial_registration")])}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")){block([JEL classification: #g("jel_codes")])}
  }
  let method-notes()={
    sec("Ethical approval",if named{"ethics-methods"}else{"ethics-methods-blind"})
    sec("Informed consent",if named{"consent-methods"}else{"consent-methods-blind"})
    sec("Preregistration",if named{"preregistration"}else{"preregistration-blind"})
  }
  let bodyflow()={
    let b=s("body")
    if has(b){
      let p=if b.has("children"){b.children}else{(b,)}
      let mi=p.position(x=>x.func()==heading and x.body in ([Method],[Methods],[METHOD],[METHODS],[Materials and Methods],[Materials and methods]))
      let end=if mi==none{p.len()}else{range(mi+1,p.len()).find(j=>p.at(j).func()==heading and p.at(j).at("depth",default:1)==1)}
      let at=if end==none{p.len()}else{end}
      flow(p.slice(0,at).join())
      method-notes()
      flow(p.slice(at).join())
    }else{method-notes()}
  }
  let capture(x,only:false)={
    show figure:f=>context{
      if f.kind in (table,image){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        let orig=if p==none{f.body}else{p.body}
        let caption=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:orig,title:caption,alt:f.at("alt",default:none),supplement:f.supplement,translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<aph-art>])
        if not only{block(width:100%,above:6pt,below:6pt,align(center,[#f.supplement #n is presented after the reference list.]))}
      }else{f}
    }
    show table:t=>{
      pdf.artifact([#metadata((raw:true,kind:table,body:t))<aph-art>])
      if not only{block(width:100%,above:6pt,below:6pt,align(center,[Unnumbered table is presented after the reference list.]))}
    }
    if only{
      show selector(text).or(heading,math.equation,ref,raw,list,enum,parbreak,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata((pos:f.location(),))<aph-note>])}
      pdf.artifact(x)
    }else{flow(x)}
  }
  let notes()={sec("Notes","notes")}
  let note-symbol(i)=numbering("a",i)
  let artwork(k)=context{
    let rows=query(<aph-art>).map(m=>m.value).filter(x=>x.kind==k)
    for (i,r) in rows.enumerate(){
      if mode not in ("figures","tables") or i>0{pagebreak(weak:true)}
      if k==table{
        counter("aph-table-note").update(0)
      }
      let draw()={
        if r.at("raw",default:false){r.body}
        else{
          figure(r.body,kind:k,supplement:r.supplement,numbering:if r.n==none{none}else{n=>r.n},caption:r.title,alt:r.alt)
          if r.translated!=none{block(r.translated)}
          if r.note!=none{block(r.note)}
          if r.footnotes!=none{r.footnotes}
        }
      }
      if k==table{
        show figure.where(kind:table):set block(breakable:true)
        show footnote:f=>{
          counter("aph-table-note").step()
          context{
            let n=note-symbol(counter("aph-table-note").get().first())
            [#super(n)#metadata((table-index:i,n:n,body:f.body,pos:f.location()))<aph-table-note>]
          }
        }
        draw()
      }else{draw()}
      if k==table{
        context for m in query(<aph-table-note>).filter(m=>m.value.table-index==i){
          block(width:100%,above:4pt,[#super(m.value.n) #m.value.body])
        }
      }
    }
  }
  let main-tail()={if not named{sec("AI use disclosure","ai-declaration-blind")}}
  let refs()={
    if has(s("bibliography")) or has(s("bib_manual")){
      pagebreak(weak:true)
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
        {
          set heading(numbering:(..ns)=>if ns.pos().len()==1{[Appendix #letter.]}else{[]})
          if cuts.len()==0{heading(level:1)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  let cover-form()={
    if named{
      set text(size:11pt)
      set par(first-line-indent:0pt,leading:4pt,spacing:6pt)
      [Dear AJM Editor-in-Chief,]
      parbreak()
      [I/we are submitting the following paper to AJM.]
      parbreak()
      let check(k,label)=[#if g(k,d:false){[\[X\]]}else{[\[ \]]} #label]
      grid(columns:(35%,65%),stroke:.5pt,inset:7pt,
        [*Title*],title,
        [*Type of study*],if g("cover_study_type")!="unspecified"{g("cover_study_type")},
        [*Contributes to general management literature via*],g("cover_contribution_type"),
        [*Contributions to academic theory/literature*],s("cover-academic-contributions"),
        [*Implications for practitioner audience*],s("cover-practitioner-implications"),
        [*Originality / author confirmations*],[
          #block(check("cover_original",[The submitted paper is original.]))
          #block(check("cover_rights",[I/we have the rights to this work.]))
          #block(check("cover_first_publication",[First publication at AJM, not published or under consideration elsewhere.]))
          #block(check("cover_permissions",[Necessary third-party permissions have been obtained and can be supplied.]))
        ],
      )
      flow(s("cover-letter"))
      parbreak()
      [Sincerely,]
      parbreak()
      authors.map(a=>a.name).join(", ")
    }
  }
  if mode=="title"{titleline();if named{ident();declarations()}}
  else if mode=="supplement"{titleline(t:[Supporting information]);titleline();flow(s("supplement"));refs()}
  else if mode=="cover"{cover-form()}
  else if mode in ("figures","tables"){
    capture({s("body");s("tables");s("figures");appendix()},only:true)
    artwork(if mode=="tables"{table}else{image})
    if mode=="figures"{sec("Figure legends","figure-legends")}
  }else{
    titleline()
    if named and (authors.len()>0 or has(s("contact-details")) or has(s("conflicts")) or has(s("acknowledgements"))){
      ident();declarations();pagebreak(weak:true);titleline()
    }
    abstract()
    counter(heading).update(0)
    capture({bodyflow();s("tables");s("figures")})
    main-tail()
    notes()
    refs()
    capture(appendix())
    artwork(table)
    artwork(image)
    sec("Figure legends","figure-legends")
    if mode=="review-copy"{
      sec("Supporting information","supplement")
      if named and (has(s("cover-letter")) or has(s("cover-academic-contributions")) or has(s("cover-practitioner-implications")) or g("cover_study_type") not in ("","unspecified")){pagebreak(weak:true);cover-form()}
    }else{
      if has(s("supplement")){block(emph[Supporting information supplied separately.])}
      if named and (has(s("cover-letter")) or has(s("cover-academic-contributions")) or has(s("cover-practitioner-implications"))){block(emph[Cover letter supplied separately.])}
    }
  }
}
