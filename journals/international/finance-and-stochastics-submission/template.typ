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
  let shorten(value,limit:56)={
    let out=""
    for word in value.split(" "){
      if (out+" "+word).len()>limit{break}
      out=if out==""{word}else{out+" "+word}
    }
    out
  }
  let short-title=if has(g("running_title")){g("running_title")}else{shorten(title)}
  let author-run=if named and authors.len()>2{shorten(authors.first().name,limit:48)+" et al."}else if named and authors.len()>0{shorten(authors.map(a=>a.name).join(" · "))}else{short-title}
  set page(paper:"a4",margin:(left:25.4mm,right:65.6mm,top:31.6mm,bottom:71.4mm),numbering:none,
    header:context{
      let n=counter(page).get().first()
      if n>1{
        set text(font:latin-serif,size:8pt)
        if calc.odd(n){[#short-title #h(1fr) #n]}else{[#n #h(1fr) #author-run]}
        line(length:100%,stroke:0.4pt)
      }
    },header-ascent:10pt)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:15pt,leading:2pt,spacing:2pt,justify:true)
  set heading(numbering:"1.1")
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:"algorithm"):set par(spacing:4pt,leading:3pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    c.body
  }))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:7pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):set block(above:6pt,below:6pt)
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:line(length:66%,stroke:0.4pt))
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(leading:1.5pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<ejhe-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ejhe-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ejhe-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<ejhe-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:17pt,sticky:true,align(left,text(size:13pt,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details(notes:true)={
    if authors.len()>0{
      let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all=authors.map(affs).flatten().dedup()
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      let names=authors.map(a=>[#a.name#if all.len()>1 and affs(a).len()>0{super(affs(a).map(x=>str(all.position(v=>v==x)+1)).join(","))}])
      let addresses={
        for a in authors{
          if a in selected or (selected.len()==0 and a==fallback){block([Corresponding author: #a.name])}
          for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
            let x=a.at(key,default:"")
            if has(x) and (notes or key!="note"){block([#lab: #x])}
          }
        }
        if has(g("corresponding_phone")){block([Telephone: #g("corresponding_phone")])}
        if has(g("corresponding_fax")){block([Fax: #g("corresponding_fax")])}
        for (i,u) in all.enumerate(){block([#if all.len()>1{super(str(i+1))}#u])}
      }
      block(width:100%,below:12pt,[#strong(names.join([ · ])) #if notes{footnote(numbering:n=>"✉",addresses)}])
      if notes{counter(footnote).update(0)}else{addresses}
    }
    if notes{sect("Author note","author-note");sect("Contact details","contact-details")}
  }
  let abstract()={
    if available("abstract"){block(width:100%,above:6pt,below:6pt,[#strong[Abstract] #s("abstract")])}
    if meta.keywords_list.len()>0{block(width:100%,above:4pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
    if has(g("msc_codes")) or available("body"){block(width:100%,above:4pt,[#strong[Mathematics Subject Classification] #g("msc_codes")])}
    if has(g("jel_codes")) or available("body"){block(width:100%,above:4pt,[#strong[JEL Classification] #g("jel_codes")])}
    sect("Trial registration","trial-registration")
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:8pt,leading:1.5pt,entry-spacing:3pt,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let envs=("theorem","lemma","proposition","corollary","definition","example","remark")
  let env-selector=envs.slice(1).fold(selector(figure.where(kind:envs.first())),(acc,k)=>acc.or(figure.where(kind:k)))
  let math-section(prefix,doc)={
    counter(math.equation).update(0)
    for k in envs{counter(figure.where(kind:k)).update(0)}
    set math.equation(numbering:n=>if prefix==""{"("+str(n)+")"}else{"("+prefix+"."+str(n)+")"})
    show env-selector:set figure(numbering:n=>if prefix==""{str(n)}else{prefix+"."+str(n)})
    show env-selector:f=>{
      for k in envs.filter(k=>k!=f.kind){counter(figure.where(kind:k)).step()}
      f
    }
    doc
  }
  let sections(doc,append:false)={
    if not has(doc){return}
    let bits=if doc.has("children"){doc.children}else{(doc,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{
      if append{heading(numbering:none)[Appendix A];math-section("A",doc)}
      else{math-section("",doc)}
    }else{
      if cuts.first()>0{math-section("",bits.slice(0,cuts.first()).join())}
      for i in range(cuts.len()){
        let start=cuts.at(i)
        let stop=cuts.at(i+1,default:bits.len())
        if append{
          let letter=numbering("A",i+1)
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          math-section(letter,bits.slice(start,stop).join())
        }else{math-section(str(i+1),oni-run-in-headings(bits.slice(start,stop).join(),levels:(4,5)))}
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    block([Finance and Stochastics])
    if named{author-details(notes:false)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let declarations()={
    heading(numbering:none)[Statements and Declarations]
    let decl(t,k,required:false)=if required or available(k){heading(level:2,numbering:none,t);s(k);parbreak()}
    decl("Funding","funding")
    decl("Competing interests","conflicts")
    decl("Ethics approval","ethics")
    decl("Consent to participate","consent-participate")
    decl("Consent to publish","consent-publication")
    decl("Author contributions","author-contributions")
    decl("Data availability","data-availability")
    decl("Use of generative AI","ai-declaration")
  }
  let blind-declarations()={
    sect("Ethics approval","ethics-blind")
    sect("Consent to participate","consent-participate-blind")
    sect("Consent for publication","consent-publication-blind")
    sect("Data availability","data-availability-blind")
    sect("Use of generative AI","ai-declaration-blind")
  }
  let has-private=authors.len()>0 or ("author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available)
  if mode=="title"{title-block();if named{author-details()}}
  else if mode=="statements"{title-block();if named{author-details();sect("Acknowledgments","acknowledgements");declarations()}else{blind-declarations()}}
  else if mode=="abstract"{title-block();abstract()}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named{author-details()}
    abstract()
    counter(heading).update(0)
    sections(s("body"))
    sect("Tables","tables")
    sect("Figures","figures")
    sect("Additional figure captions","figure-legends")
    if available("appendix"){sections(s("appendix"),append:true)}
    if named{
      sect("Acknowledgments","acknowledgements")
      if ("funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available){declarations()}
    }else{blind-declarations()}
    refs()
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
    }
  }
}
