#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let accepted=g("phase",d:"initial")=="accepted"
  let body-size=if accepted{12pt}else{10pt}
  let leading=if accepted{15.6pt}else{4pt}
  let gap=if accepted{15.6pt}else{7pt}
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.3in,leading:leading,spacing:gap,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:body-size,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:if accepted{20pt}else{12pt},below:if accepted{15.6pt}else{6pt},sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
  show heading.where(level:4):h=>strong([#h.body. ])
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,{
    if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    c.body
  }))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:leading,spacing:gap,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none)
  show footnote.entry:set text(size:body-size)
  show footnote.entry:set par(leading:leading,spacing:gap,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<eeps-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("eeps-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<eeps-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<eeps-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:body-size,weight:"bold",t)))}
  let sect(t,k)=if available(k){heading(numbering:none,t);s(k);parbreak()}
  let author-details(notes:true)={
    if authors.len()>0{
      let affs(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
      let all=authors.map(affs).flatten().dedup()
      align(center,{
        let names=authors.map(a=>[#a.name#if all.len()>1 and affs(a).len()>0{super(affs(a).map(x=>str(all.position(v=>v==x)+1)).join(","))}])
        block(names.join([, ],last:if names.len()>2{[, and ]}else{[ and ]}))
        for (i,u) in all.enumerate(){block([#if all.len()>1{super(str(i+1))}#u])}
      })
      heading(numbering:none)[Author information]
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for a in authors{
        let corresponding=a in selected or (selected.len()==0 and a==fallback)
        if corresponding{
          if not accepted or not notes{block([Corresponding author: #a.name])}
        }
        for (lab,key) in (("E-mail","email"),("ORCID","orcid"),("Address","address"),("Present address","present_address"),("Author note","note")){
          let x=a.at(key,default:"")
          if has(x) and (notes or key in ("email","address","orcid","present_address")) and (not accepted or not notes or not corresponding or key not in ("email","present_address")){block([#lab: #x])}
        }
      }
    }
    if notes and accepted and authors.len()>0{
      let cas=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if cas.len()==0 and fallback!=none{cas=(fallback,)}
      for ca in cas{
        let present=ca.at("present_address",default:"")
        let address=if has(present){present}else{ca.at("address",default:"")}
        let email=ca.at("email",default:"")
        let detail=[Corresponding author: #ca.name#if has(address){[; #address]}#if has(email){[; #email]}]
        footnote(numbering:n=>[],detail)
      }
    }
    if notes{sect("Author note","author-note");sect("Contact details","contact-details")}
    if notes and not accepted{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
  }
  let abstract()={
    if available("abstract"){
      heading(numbering:none)[Abstract]
      set par(first-line-indent:0pt)
      s("abstract")
      if available("trial-registration"){parbreak();[Trial registration: #s("trial-registration")]}
      parbreak()
    }
    if not available("abstract") and available("trial-registration"){sect("Trial registration","trial-registration")}
    if meta.keywords_list.len()>0{block(width:100%,above:gap,[#emph[Keywords:] #meta.keywords_list.join(", ")])}
    if has(g("jel_codes")) or available("body") or available("abstract"){block(width:100%,above:gap,[#strong[JEL classification:] #g("jel_codes")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:gap,hanging-indent:1em)}
    else{s("bib_manual")}
  }
  let appendix()={
    let content=s("appendix")
    if not has(content){return}
    let bits=if content.has("children"){content.children}else{(content,)}
    let cuts=range(bits.len()).filter(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)
    if cuts.len()==0{
      heading(numbering:none)[Appendix A]
      content
    }
    else{
      for i in range(cuts.len()){
        let letter=numbering("A",i+1)
        let start=if i==0{0}else{cuts.at(i)}
        let stop=cuts.at(i+1,default:bits.len())
        {
          set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:if accepted{20pt}else{12pt},below:if accepted{15.6pt}else{6pt},sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    block([Environmental Economics and Policy Studies])
    if named{author-details(notes:false)}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  let declarations()={
    if named and accepted{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}
    let key=if named{"conflicts"}else{"conflicts-blind"}
    if available("body") or available(key) or available(if named{"ethics"}else{"ethics-blind"}) or (named and g("conflict_status")=="none") or (accepted and g("experiments",d:false)){heading(numbering:none)[Compliance with Ethical Standards]}
    if available("body") or available(key) or (named and g("conflict_status")=="none"){
      heading(level:2,numbering:none)[Conflict of interest]
      if available(key){s(key)}
      else if named and g("conflict_status")=="none"{[The authors declare that they have no conflict of interest.]}
      parbreak()
    }
    let ethics-key=if named{"ethics"}else{"ethics-blind"}
    if available(ethics-key) or (accepted and g("experiments",d:false)){
      heading(level:2,numbering:none)[Ethical standards]
      s(ethics-key)
      parbreak()
    }
    if named{
      sect("Consent to participate","consent-participate")
      sect("Consent for publication","consent-publication")
      sect("Author contributions","author-contributions")
      sect("Data availability","data-availability")
      sect("Use of generative AI","ai-declaration")
    }else{
      sect("Consent to participate","consent-participate-blind")
      sect("Consent for publication","consent-publication-blind")
      sect("Data availability","data-availability-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
  }
  if mode=="title"{
    title-block()
    if named{author-details()}
    abstract()
  }
  else if mode=="abstract"{title-block();abstract()}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named{author-details()}
    abstract()
    if available("body"){pagebreak(weak:true);counter(footnote).update(0);counter(heading).update(0)}
    oni-run-in-headings(s("body"),levels:(4,5))
    sect("Tables","tables")
    sect("Figures","figures")
    sect("Additional figure captions","figure-legends")
    if available("appendix"){pagebreak(weak:true);appendix()}
    declarations()
    if available("bibliography") or available("bib_manual"){pagebreak(weak:true);refs()}
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
    }
  }
}
