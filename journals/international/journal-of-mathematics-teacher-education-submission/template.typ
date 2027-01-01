#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let available(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let target=g("target_journal",d:"jmte")
  let voc=target=="voc"
  let naer=target=="naer"
  let he=target=="he"
  let aer=target=="aer"
  let jdpd=target in ("jdpd","arqol")
  let theory=target=="theory-society"
  let edu=target in ("jec","ihe","ijtde","rhe","sex-roles","sir","asap","arqol","jhs","iea","gender-issues","etin","jset","jrefe","voc","naer")
  let data-required=edu and (target not in ("jrefe","voc","naer") or g("original_research",d:true))
  let ijtde=target in ("ijtde","rhe","sex-roles","asap","arqol","ecpr","he","aer")
  let team=target=="team"
  let rhe=target=="rhe"
  let body-size=if rhe{12pt}else{10pt}
  let leading=if rhe{15.6pt}else if theory{13pt}else{4pt}
  let gap=if rhe{15.6pt}else if theory{13pt}else{7pt}
  let named=not meta.is_blind
  let authors=if named{meta.at("authors",default:())}else{()}
  let title=g("title")
  set document(title:title,author:if mode=="manuscript" or mode=="complete" or mode=="title"{authors.map(a=>a.name)}else{()})
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:body-size,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0pt,leading:leading,spacing:gap,justify:false)
  set par.line(numbering:if target=="jset" and mode in ("manuscript","complete"){"1"}else{none})
  set heading(numbering:if target in ("jmte","sir","asap","iea","naer"){"1.1"}else{none})
  show heading:set text(size:body-size,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)).or(heading.where(level:3)):set block(width:100%,above:if rhe{20pt}else if theory{20pt}else{12pt},below:if rhe{15.6pt}else if theory{13pt}else{6pt},sticky:true)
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
  show table.cell:set par(leading:leading,spacing:if rhe{15.6pt}else if theory{13pt}else{5pt},first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  show footnote.entry:set text(size:if rhe{12pt}else{9pt})
  show footnote.entry:set par(leading:if rhe{15.6pt}else if theory{11.7pt}else{3pt},spacing:if rhe{15.6pt}else if theory{11.7pt}else{3pt},first-line-indent:0pt)
  show footnote.entry:e=>context{if not query(<jmte-table-note>).any(m=>m.value.loc==e.note.location()){e}}
  let table-body(body)=context{
    let owner=here()
    let tc=counter("jmte-table-note")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<jmte-table-note>#super(mark)]
        }
      }
      body
    }
    context for e in query(<jmte-table-note>).map(m=>m.value).filter(e=>e.owner==owner){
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
  let title-block(t:title)=if has(t){block(width:100%,below:10pt,sticky:true,text(size:if rhe{12pt}else{14pt},weight:"bold",t))}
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
    if not he{sect("Funding","funding")}
    heading(numbering:none,if ijtde{[Declarations]}else{[Statements and Declarations]})
    if he{sect("Funding","funding")}
    heading(level:2,numbering:none)[Competing interests]
    if available("conflicts"){s("conflicts")}
    sect("Ethics approval","ethics")
    sect("Consent to participate","consent-participate")
    sect("Consent for publication","consent-publication")
    sect("Author contributions","author-contributions")
    if data-required{heading(level:2,numbering:none)[Data availability];s("data-availability")}else{sect("Data availability","data-availability")}
    sect("Materials availability","materials-availability")
    sect("Code availability","code-availability")
    if not naer and not he and not aer{sect("Use of generative AI","ai-declaration")}
  }
  let voc-declarations()={
    let decl(title,k,required:false)={
      let key=if named{k}else{k+"-blind"}
      if required or available(key){heading(level:2,numbering:none,title);s(key);parbreak()}
    }
    heading(numbering:none)[Statements and Declarations]
    decl("Funding","funding")
    decl("Competing interests","conflicts",required:named)
    if named{decl("Ethics approval","ethics");decl("Consent to participate","consent-participate");decl("Consent for publication","consent-publication");decl("Author contributions","author-contributions")}
    decl("Data availability","data-availability",required:data-required)
    decl("Materials availability","materials-availability");decl("Code availability","code-availability")
  }
  let abstract()={
    if available("abstract") or (jdpd and has(g("trial_registration"))){
      heading(numbering:none)[Abstract]
      if available("abstract"){s("abstract");parbreak()}
      if jdpd and has(g("trial_registration")){block([#strong[Trial registration:] #g("trial_registration")])}
    }
    if meta.keywords_list.len()>0{block(width:100%,above:6pt,[#strong[Keywords] #meta.keywords_list.join(" · ")])}
  }
  let refs()=if available("bibliography") or available("bib_manual"){
    heading(numbering:none)[References]
    if available("bibliography"){render-bib(s("bibliography"),size:body-size,leading:leading,entry-spacing:if rhe{15.6pt}else if theory{13pt}else{5pt},hanging-indent:1em)}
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
          show heading.where(level:1):h=>block(width:100%,above:if rhe{20pt}else if theory{20pt}else{12pt},below:if rhe{15.6pt}else if theory{13pt}else{6pt},sticky:true,strong([Appendix #letter. #h.body]))
          bits.slice(start,stop).join()
        }
      }
    }
  }
  let supplement()={
    set par.line(numbering:none)
    title-block(t:[Supplementary information])
    title-block()
    if target in ("iea","gender-issues","ajc","jset","jrefe","voc","naer","he","aer"){
      block(width:100%,above:4pt,align(center,if target=="iea"{"International Environmental Agreements: Politics, Law and Economics"}else if target=="gender-issues"{"Gender Issues"}else if target=="ajc"{"Asian Journal of Criminology"}else if target=="jset"{"Journal of Science Education and Technology"}else if voc{"Vocations and Learning"}else if naer{"Journal of New Approaches in Educational Research"}else if he{"Higher Education"}else if aer{"The Australian Educational Researcher"}else{"The Journal of Real Estate Finance and Economics"}))
      if named and authors.len()>0{
        let selected=authors.filter(a=>a.at("corresponding",default:false))
        let fallback=authors.find(a=>has(a.at("email",default:"")))
        for a in authors{
          let units=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
          block(width:100%,above:3pt,sticky:true,[#strong(a.name)#if units.len()>0{[ — #units.join("; ")]}])
          if a in selected or (selected.len()==0 and a==fallback){
            if has(a.at("email",default:"")){block(width:100%,[Corresponding author: #a.email])}
          }
        }
      }
    }
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation){counter(c).update(0)}
    s("supplement")
    if target not in ("jset","voc","naer") or mode!="complete"{sect("Supplementary file captions","supplementary-caption")}
  }
  let biography()=if named and available("author-biography"){
    heading(numbering:none)[Author biographies]
    if authors.len()>0{
      let names=authors.map(a=>a.name.clusters().map(c=>if c in ("\\",".","+","*","?","(",")","[","]","{","}","^","$","|"){"\\"+c}else{c}).join()).join("|")
      show regex(names):strong
      s("author-biography")
    }else{s("author-biography")}
  }
  if mode=="biography"{title-block();biography()}
  else if mode=="title"{title-block();if named{author-details();if ijtde or team or target in ("ajc","etin","jset","naer"){private()}else{sect("Acknowledgments","acknowledgements");sect("Funding","funding")}};if ijtde and not aer{abstract()}}
  else if mode=="statements"{title-block();if named{author-details();if voc{voc-declarations()}else{private()}}}
  else if mode=="cover"{title-block(t:[Cover letter]);title-block();if named{author-details();sect("Cover letter","cover-letter")}}
  else if mode=="supplement"{supplement();refs()}
  else{
    title-block()
    let has-private=authors.len()>0 or ("group-authorship","author-note","contact-details","acknowledgements","funding","conflicts","ethics","consent-participate","consent-publication","author-contributions","data-availability","ai-declaration","materials-availability").any(available)
    if named and has-private{
      author-details()
      if voc{sect("Acknowledgments","acknowledgements")}else if not team{private()}
      if available("body") or available("abstract"){pagebreak(weak:true);title-block()}
    }
    abstract()
    if (team or he) and has(g("word_count")){block([Word count: #g("word_count")])}
    if naer or he or aer or ("indigenous-positionality","indigenous-positionality-blind","indigenous-research-protocols","indigenous-research-protocols-blind").any(available){
      let b=s("body")
      let items=if has(b){b.at("children",default:(b,))}else{()}
      let mi=items.position(x=>x.func()==heading and x.at("depth",default:1)==1 and x.body in ([Methods],[Method],[METHODS],[Materials and Methods],[Materials and methods],[Methodology]))
      let stop=if mi==none{none}else{range(mi+1,items.len()).find(i=>items.at(i).func()==heading and items.at(i).at("depth",default:1)==1)}
      let ai=if named{"ai-declaration"}else{"ai-declaration-blind"}
      let tail()={if available(ai){heading(level:2,numbering:none)[Use of generative AI];s(ai);parbreak()};for (label,k) in (("Positionality","indigenous-positionality"),("Indigenous research protocols, cultural safety and ethics","indigenous-research-protocols")){let field=if named{k}else{k+"-blind"};if available(field){heading(level:2,numbering:none,label);s(field);parbreak()}}}
      let content=items.enumerate().map(((i,x))=>if stop!=none and i==stop{tail()+x}else{x}).join()
      oni-run-in-headings(content,levels:(4,5))
      if stop==none{tail()}
    }else{oni-run-in-headings(s("body"),levels:(4,5))}
    sect("Tables","tables")
    sect("Figures","figures")
    appendix()
    sect("Additional figure captions","figure-legends")
    if voc and (has-private or available("body") or available("abstract") or ("funding-blind","conflicts-blind","data-availability-blind","code-availability-blind","ai-declaration-blind").any(available)){sect("Use of generative AI",if named{"ai-declaration"}else{"ai-declaration-blind"});voc-declarations()}
    if not named and not voc{
      if team{heading(numbering:none)[Statements and Declarations]}
      sect("Funding","funding-blind")
      if data-required{heading(level:2,numbering:none)[Data availability];s("data-availability-blind")}else{sect("Data availability","data-availability-blind")}
      if team{heading(level:2,numbering:none)[Competing interests];s("conflicts-blind");parbreak()}else{sect("Competing interests","conflicts-blind")}
      sect("Materials availability","materials-availability-blind")
      sect("Code availability","code-availability-blind")
      if not naer and not he and not aer{sect("Use of generative AI","ai-declaration-blind")}
    }
    if team and named{private()}
    if named and target in ("jrefe","naer") and not has-private and data-required and available("body"){heading(numbering:none)[Data availability];s("data-availability");parbreak()}
    refs()
    if named and available("author-biography"){if mode=="complete"{pagebreak(weak:true);biography()}else{block([Author biographies accompany the submission separately.])}}
    if target in ("jset","voc","naer"){sect("Supplementary material captions","supplementary-caption")}
    if mode=="complete"{if available("supplement") or available("supplementary-caption"){pagebreak(weak:true);supplement()};if named{sect("Cover letter","cover-letter")}}
    else{
      if available("supplement") or available("supplementary-caption"){block([Supplementary information accompanies the manuscript separately.])}
      if named and available("cover-letter"){block([The cover letter accompanies the submission separately.])}
    }
  }
}
