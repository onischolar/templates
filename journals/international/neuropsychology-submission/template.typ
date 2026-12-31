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
  set page(paper:"us-letter",margin:1in,header:context{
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
    grid(columns:(1fr,auto),column-gutter:12pt,if has(rt){upper(rt)}else{[]},str(counter(page).get().first()))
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
    sec("Contact details","contact-details")
    sec("Author note","author-note")
  }
  let declarations()={
    if named{
      for (label,key) in (("Acknowledgments","acknowledgements"),("Data availability statement","data-availability"),("Funding","funding"),("Conflict of interest","conflicts"),("Ethics approval","ethics"),("Patient consent","consent-participate"),("Consent for publication","consent-publication"),("Permissions","permissions"),("Author contributions (CRediT)","author-contributions"),("Preregistration","preregistration")){
        sec(label,key)
      }
      if has(g("trial_registration")){block([Clinical trial registration: #g("trial_registration")])}
    }
  }
  let abstract()={
    let fields=(("Objective","abstract-objective"),("Method","abstract-method"),("Results","abstract-results"),("Conclusions","abstract-conclusions"))
    let legacy=("abstract-introduction","abstract-methods","abstract-conclusion")
    if has(s("abstract")) or fields.any(p=>has(s(p.last()))) or legacy.any(k=>has(s(k))) or has(s("body")){
      heading(numbering:none)[Abstract]
      {
        set par(first-line-indent:0pt)
        let parts=fields.map(p=>{
          let x=s(p.last())
          if p.last()=="abstract-objective" and not has(x){x=s("abstract-introduction")}
          if p.last()=="abstract-method" and not has(x){x=s("abstract-methods")}
          if p.last()=="abstract-conclusions" and not has(x){x=s("abstract-conclusion")}
          [#strong[#p.first():] #if has(x){x}]
        })
        parts.join([ ])
        if has(s("abstract")){block(s("abstract"))}
      }
    }
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
    let kp=(("Question","key-question"),("Findings","key-findings"),("Importance","key-importance"),("Next steps","key-next-steps"))
    if has(s("body")) or kp.any(p=>has(s(p.last()))){
      heading(numbering:none)[Key points]
      for (label,key) in kp{block([#strong[#label:] #if has(s(key)){s(key)}])}
    }
  }
  let method-notes()={
    let key(k)=if named{k}else{k+"-blind"}
    let pairs=(("Ethics approval","ethics"),("Informed consent","consent-participate"))
    for (label,k) in pairs{if has(s(key(k))){heading(level:2,numbering:none,label);flow(s(key(k)))}}
    if has(s(key("transparency"))) or has(s(key("data-availability"))) or has(s(key("preregistration"))){
      heading(level:2,numbering:none)[Transparency and openness]
      flow(s(key("transparency")))
      flow(s(key("data-availability")))
      flow(s(key("preregistration")))
    }
  }
  let bodyflow()={
    let body=s("body")
    if has(body){
      let p=if body.has("children"){body.children}else{(body,)}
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
      heading(numbering:none)[Endnotes]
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
  let main-tail()={sec("AI use disclosure",if named{"ai-declaration"}else{"ai-declaration-blind"})}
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
  if mode=="title"{titleline();if named{ident();declarations()}}
  else if mode=="supplement"{titleline(t:[Supporting information]);titleline();flow(s("supplement"));refs()}
  else if mode=="appendix"{titleline();appendix();refs()}
  else if mode=="cover"{titleline(t:[Cover letter]);titleline();if named{ident();flow(s("cover-letter"))}}
  else if mode in ("figures","tables"){
    capture({s("body");s("tables");s("figures")},only:true)
    artwork(if mode=="tables"{table}else{image})
  }else{
    titleline()
    if named{ident();declarations()}
    if has(s("abstract")) or has(s("body")){pagebreak(weak:true);abstract()}
    if has(s("body")){pagebreak(weak:true);titleline()}
    capture({bodyflow();s("tables");s("figures")})
    main-tail()
    refs()
    notes()
    artwork(table)
    artwork(image)
    sec("Figure legends","figure-legends")
    appendix()
    if mode=="review-copy"{
      sec("Supporting information","supplement")
      if named{sec("Cover letter","cover-letter")}
    }
  }
}
