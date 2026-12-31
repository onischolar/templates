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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:13pt,spacing:13pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:20pt,below:13pt,sticky:true)
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic",weight:"bold")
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
  show table.cell:set par(leading:13pt,spacing:13pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:9pt)
  show footnote.entry:set par(leading:11.7pt,spacing:11.7pt,first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<rasp-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("rasp-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<rasp-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<rasp-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,align(center,text(size:14pt,weight:"bold",t)))}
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
    sect("Funding","funding")
    heading(numbering:none)[Statements and Declarations]
    heading(level:2,numbering:none)[Competing interests]
    if available("conflicts"){s("conflicts")}
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Author contributions","author-contributions")
    sect("Data availability","data-availability")
    sect("Use of generative AI","ai-declaration")
  }
  let abstract()={
    let focuses=("hypothesis":"Hypothesis","question":"Research Question","objectives":"Objectives")
    let endings=("conclusion":"Conclusion","implications":"Implications","both":"Conclusion/Implications")
    let parts=(("Background","abstract-background"),(focuses.at(g("abstract_focus",d:"question"),default:"Research Question"),"abstract-objective"),("Method","abstract-methods"),("Results","abstract-results"),(endings.at(g("abstract_end",d:"both"),default:"Conclusion/Implications"),"abstract-conclusions"))
    if available("abstract") or parts.any(x=>available(x.last())){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      for (label,key) in parts{block(width:100%,above:13pt,below:13pt,[#strong(label) #if available(key){s(key)}])}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:13pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:10pt,leading:13pt,entry-spacing:13pt,hanging-indent:1em)}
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
          show heading.where(level:1):h=>block(width:100%,above:20pt,below:13pt,sticky:true,strong([Appendix #letter. #h.body]))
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
        pdf.artifact([#metadata((n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<rasp-artwork-export>])
      }
    }
    show figure.where(kind:if kind==image{table}else{image}):none
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<rasp-hidden-source-note>])}
    pdf.artifact(body)
  }
  let artwork(legends:false,kind:image)=context{
    for (i,x) in query(<rasp-artwork-export>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if kind==image and not legends{align(center,x.body)}
      if x.n!=none or x.title!=none{block(width:100%,above:6pt,sticky:true,[#strong[#x.supplement #x.n]#if x.title!=none{[ #x.title]}])}
      if kind==table{table-body(x.body)}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  if mode=="title"{title-block();if named{author-details();sect("Acknowledgments","acknowledgements");sect("Funding","funding")}}
  else if mode=="statements"{title-block();if named{author-details();private()}}
  else if mode=="abstract"{title-block();abstract()}
  else if mode in ("figures","captions","tables"){
    show footnote.entry:e=>context{if not query(<rasp-hidden-source-note>).any(m=>m.value==e.note.location()){e}}
    if mode=="captions"{sect("Additional figure captions","figure-legends")}
    let kind=if mode=="tables"{table}else{image}
    capture({s("body");s("tables");s("figures");appendix()},kind:kind)
    artwork(legends:mode=="captions",kind:kind)
  }
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    if named and (authors.len()>0 or ("group-authorship","author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration").any(available)){
      author-details()
      private()
      if available("body") or available("abstract") or ("abstract-background","abstract-objective","abstract-methods","abstract-results","abstract-conclusions").any(available){pagebreak(weak:true);title-block()}
    }
    abstract()
    oni-run-in-headings(s("body"),levels:(4,5))
    sect("Tables","tables")
    sect("Figures","figures")
    appendix()
    sect("Additional figure captions","figure-legends")
    if not named{
      sect("Data availability","data-availability-blind")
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
