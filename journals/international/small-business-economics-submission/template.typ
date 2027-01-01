#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let eer=g("target_journal",d:"sbe")=="eer"
  let jmc=g("target_journal",d:"sbe")=="jmc"
  let jeg=g("target_journal",d:"sbe") in ("jeg","eer","jtt","jmc")
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title" or (jmc and mode=="supplement"){authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:4pt,spacing:7pt,justify:false)
  set heading(numbering:"1.1")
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
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:3pt,spacing:3pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<sbe-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("sbe-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<sbe-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<sbe-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let private()={
    sect("Acknowledgments","acknowledgements")
    if not eer{sect("Funding","funding")}
    heading(numbering:none)[Statements and Declarations]
    if eer{heading(level:2,numbering:none)[Funding];s("funding")}
    heading(level:2,numbering:none)[Competing interests]
    if available("conflicts"){s("conflicts")}
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Author contributions","author-contributions")
    if jeg and (available("body") or available("abstract")){heading(level:2,numbering:none)[Data availability];s("data-availability")}else{sect("Data availability","data-availability")}
    sect("Use of generative AI","ai-declaration")
  }
  let abstract()={
    if available("abstract"){block(width:100%,above:6pt,[#strong[Abstract] #s("abstract")])}
    if available("plain-language-summary") or (not jeg and (available("body") or available("abstract"))){
      block(width:100%,above:6pt,[#strong[Plain English Summary] #s("plain-language-summary")])
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
    if has(g("jel_codes")) or available("body") or available("abstract"){
      block(width:100%,above:6pt,[#strong[JEL Classifications] #g("jel_codes")])
    }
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
  let body-with-ai()={
    let b=s("body");let key=if named{"ai-methods"}else{"ai-methods-blind"};if not available(key){return b}
    let bits=if has(b){b.at("children",default:(b,))}else{()}
    let i=bits.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[Methodology],[Materials and Methods],[METHODS]))
    let stop=if i==none{none}else{range(i+1,bits.len()).find(q=>bits.at(q).func()==heading and bits.at(q).at("depth",default:1)==1)}
    if stop==none{bits.join();heading(level:if i==none{1}else{2},numbering:none)[Use of generative AI];s(key);parbreak()}
    else{bits.slice(0,stop).join();heading(level:2,numbering:none)[Use of generative AI];s(key);parbreak();bits.slice(stop).join()}
  }
  let supplement()={
    title-block(t:[Supplementary information])
    title-block()
    if jmc{block([Journal of Management Control]);if named{author-details()}}
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    sect("Supplementary file captions","supplementary-caption")
  }
  if mode=="title"{title-block();if named{author-details();if eer or jmc{private()}else{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}}}
  else if mode=="statements"{title-block();if named{author-details();private()}}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named and (authors.len()>0 or ("group-authorship","author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available) or (jeg and (available("body") or available("abstract")))){
      author-details()
      private()
      if available("body") or available("abstract"){pagebreak(weak:true);title-block()}
    }
    abstract()
    oni-run-in-headings(body-with-ai(),levels:(4,5))
    sect("Tables","tables")
    sect("Figures","figures")
    appendix()
    sect("Additional figure captions","figure-legends")
    if not named{
      if jeg and (available("body") or available("abstract")){heading(level:2,numbering:none)[Data availability];s("data-availability-blind")}else{sect("Data availability","data-availability-blind")}
      sect("Competing interests","conflicts-blind")
      sect("Use of generative AI","ai-declaration-blind")
    }
    refs()
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
