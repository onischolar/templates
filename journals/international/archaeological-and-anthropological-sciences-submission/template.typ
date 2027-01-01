#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let data-required=g("article_type",d:"original") in ("original","brief")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:7pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show heading.where(level:4).or(heading.where(level:5)):h=>emph([#h.body. ])
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:c=>block(width:100%,sticky:true,align(left,[
    #if c.numbering!=none{strong([#c.supplement #context c.counter.display(c.numbering)]);[ ]}
    #c.body
  ]))
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:4pt,spacing:5pt,first-line-indent:0pt)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:9pt) if g("line_numbers",d:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  set footnote.entry(separator:none) if mode=="captions"
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<ere-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("ere-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<ere-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<ere-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,text(size:14pt,weight:"bold",t))}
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
  }
  let declarations()={
    let suffix=if named{""}else{"-blind"}
    let key(k)=k+suffix
    let mandatory=mode in ("manuscript","complete") and available("body")
    if mandatory or ("funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","code-availability").any(k=>available(key(k))){
      heading(numbering:none)[Statements and Declarations]
      for (label,k) in (("Funding","funding"),("Competing interests","conflicts"),("Ethics approval","ethics"),("Consent to participate","consent-participate"),("Consent for publication","consent-publication"),("Author contributions","author-contributions"),("Data availability","data-availability"),("Code availability","code-availability")){
        if available(key(k)) or (mandatory and k=="conflicts") or (mandatory and k=="data-availability" and data-required){
          heading(level:2,numbering:none,label);s(key(k));parbreak()
        }
      }
    }
  }
  let abstract()={
    if available("abstract"){heading(numbering:none)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:4pt,entry-spacing:5pt,hanging-indent:1em)}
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
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    set par.line(numbering:none)
    title-block(t:[Supplementary information])
    title-block()
    block([Archaeological and Anthropological Sciences])
    if named{
      let units(a)=a.at("affiliation_list",default:()).map(x=>if has(x.at("name_en",default:"")){x.name_en}else{x.at("name",default:"")}).filter(has).dedup()
      for a in authors{block([#a.name#if units(a).len()>0{[; #units(a).join("; ")]}])}
      let selected=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      if selected.len()==0 and fallback!=none{selected=(fallback,)}
      for a in selected{
        let email=a.at("email",default:"")
        if has(email){block([Corresponding author: #a.name; #email])}
      }
    }
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{
    set par.line(numbering:none)
    title-block();if named{author-details();sect("Acknowledgments","acknowledgements")}
  }else if mode=="statements"{set par.line(numbering:none);title-block();if named{author-details()};declarations()}
  else if mode=="cover"{set par.line(numbering:none);title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{set par.line(numbering:none);supplement();refs()}
  else{
    title-block()
    if named{
      {set par.line(numbering:none);author-details();sect("Acknowledgments","acknowledgements")}
      if available("body") or available("abstract"){pagebreak(weak:true);title-block()}
    }
    abstract()
    let body-with-ai()={
      let b=s("body")
      let key=if named{"ai-declaration"}else{"ai-declaration-blind"}
      if not available(key){return b}
      let bits=if has(b){b.at("children",default:(b,))}else{()}
      let method=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
      let stop=if method==none{none}else{range(method+1,bits.len()).find(i=>bits.at(i).func()==heading and bits.at(i).at("depth",default:1)==1)}
      if stop==none{bits.join();heading(level:if method==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
      else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
    }
    oni-run-in-headings(body-with-ai(),levels:(4,5))
    sect("Geographical coordinates",if not named and available("geographical-coordinates-blind"){"geographical-coordinates-blind"}else{"geographical-coordinates"})
    sect("Tables","tables");sect("Figures","figures");appendix()
    declarations()
    refs()
    sect("Additional figure captions","figure-legends")
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){sect("Supplementary file captions","supplementary-caption");block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
