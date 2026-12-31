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
  let running=if has(g("running_title")){g("running_title")}else{let words=title.split(" ");words.slice(0,calc.min(6,words.len())).join(" ")}
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right,header:context pdf.artifact({
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:4pt,spacing:0pt)
    grid(columns:(1fr,auto),column-gutter:12pt,align:(left,right),running,counter(page).display("1"))
  }))
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set block(width:100%,above:24pt,below:15.6pt,sticky:true)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set par(first-line-indent:0pt,leading:15.6pt,justify:false)
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:3)):set text(size:12pt,weight:"bold")
  show heading.where(level:1):it=>context{
    let b=it.body
    let name=if it.numbering!=none and b.has("text") and lower(b.text).starts-with("appendix "){b.text.slice(9)}else{b}
    block(width:100%,sticky:true,align(center,strong([#if it.numbering!=none{numbering(it.numbering,..counter(heading).at(it.location()));[ ]}#upper(name)])))
  }
  show heading.where(level:2):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):it=>strong([#it.body. ])
  show heading.where(level:5):it=>strong(emph([#it.body. ]))
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,align(center,{
    set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
    if c.numbering!=none{[#c.supplement #context c.counter.display(c.numbering)];linebreak()}
    c.body
  }))
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:e=>context if not query(<aph-note>).any(m=>m.value.pos==e.note.location()) and not query(<aph-table-note>).any(m=>m.value.pos==e.note.location()){e}
  set math.equation(numbering:"(1)",number-align:right)
  show raw.where(block:true):oni-raw-block
  let flow(x)={if has(x){oni-run-in-headings(x)}}
  let sec(t,k)={if has(s(k)){heading(numbering:none,t);flow(s(k));parbreak()}}
  let titleline(t:title)={if has(t){block(width:100%,sticky:true,below:15.6pt,align(center,strong(t)))}}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let ident()={
    set par(first-line-indent:0pt,leading:15.6pt,spacing:12pt)
    for a in authors{
      block([#strong(a.name)#if has(a.at("present_address",default:"")){footnote(numbering:"*",[Present address: #a.present_address])}])
      for u in aff(a){block(u)}
      let fields=(a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")).filter(has)
      if fields.len()>0{block(fields.join("; "))}
      if a.at("corresponding",default:false){block([Corresponding author])}
    }
    if not authors.any(a=>a.at("corresponding",default:false)){
      let email-auth=authors.filter(a=>has(a.at("email",default:"")))
      if email-auth.len()>0{block([Corresponding author: #email-auth.first().name])}
    }
    if has(g("correspondence_address")){block([Institutional address: #g("correspondence_address")])}
    if has(g("correspondence_phone")){block([Telephone: #g("correspondence_phone")])}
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
      if has(s("ai-declaration")){sec("AI use disclosure","ai-declaration")}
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
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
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
      }else{f}
    }
    show table:t=>pdf.artifact([#metadata((raw:true,kind:table,body:t))<aph-art>])
    show footnote:f=>{
      counter("aph-note").step()
      context{
        let n=counter("aph-note").get().first()
        [#super(str(n))#metadata((n:n,body:f.body,pos:f.location()))<aph-note>]
      }
    }
    show footnote.entry:none
    if only{
      show selector(text).or(heading,math.equation,ref,raw,list,enum,parbreak,line,rect):none
      pdf.artifact(x)
    }else{flow(x)}
  }
  let notes()=context{
    let rows=query(<aph-note>)
    if rows.len()>0 or has(s("notes")){
      pagebreak(weak:true)
      heading(numbering:none)[Footnotes]
      for row in rows{block(width:100%,[#super(str(row.value.n)) #row.value.body])}
      flow(s("notes"))
    }
  }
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
          set heading(numbering:(..ns)=>if ns.pos().len()==1{if count==1{[APPENDIX]}else{[APPENDIX #letter]}}else{[]})
          if cuts.len()==0{heading(level:1,numbering:none)[Appendix]}
          flow(pieces.slice(start,end).join())
        }
      }
    }
  }
  let cv()={if named and (has(s("cover-cv")) or has(s("author-biography"))){
    pagebreak(weak:true)
    sec("Contributor CV summaries","cover-cv")
    sec("Author biographies","author-biography")
  }}
  let cover()={titleline(t:[Cover letter]);titleline();if named{flow(s("cover-letter"));cv()}}
  if mode=="title"{titleline();if named{ident();declarations()}}
  else if mode=="abstract"{titleline();abstract()}
  else if mode=="supplement"{titleline(t:[Online supplementary material]);titleline();flow(s("supplement"));refs()}
  else if mode=="cover"{cover()}
  else if mode in ("figures","tables"){
    capture({s("body");s("tables");s("figures")},only:true)
    artwork(if mode=="tables"{table}else{image})
    if mode=="figures"{sec("Figure legends","figure-legends")}
  }else{
    titleline()
    if named and (authors.len()>0 or has(s("contact-details")) or has(s("conflicts")) or has(s("acknowledgements"))){
      ident();declarations()
      if mode=="review-copy"{pagebreak(weak:true);titleline()}
    }
    if mode=="review-copy"{abstract()}
    else if has(s("abstract")) or meta.keywords_list.len()>0 or ("abstract-introduction","abstract-methods","abstract-results","abstract-conclusion").any(k=>has(s(k))){
      block(emph[Abstract and keywords are supplied separately.])
    }
    capture({bodyflow();s("tables");s("figures")})
    main-tail()
    refs()
    notes()
    artwork(table)
    artwork(image)
    sec("Figure legends","figure-legends")
    context{
      for kind in (table,image){
        let count=query(<aph-art>).filter(m=>m.value.kind==kind and not m.value.at("raw",default:false) and m.value.n!=none).len()
        counter(figure.where(kind:kind)).update(count)
      }
    }
    appendix()
    if mode=="review-copy"{
      sec("Online supplementary material","supplement")
      if named and (has(s("cover-letter")) or has(s("cover-cv")) or has(s("author-biography"))){pagebreak(weak:true);cover()}
    }else{
      if has(s("supplement")){block(emph[Online supplementary material is supplied separately.])}
      if named and (has(s("cover-letter")) or has(s("cover-cv")) or has(s("author-biography"))){block(emph[Cover letter and contributor CV summaries are supplied separately.])}
    }
  }
}