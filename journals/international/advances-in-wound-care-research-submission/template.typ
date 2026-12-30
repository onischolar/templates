#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",d:"main")
  let initial=false
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center,header:if named and mode in ("main","complete","title"){align(right,text(size:10pt,if has(m("first_author_surname")){m("first_author_surname")}else if authors.len()>0{authors.first().name}))})
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:12pt,first-line-indent:0pt,justify:false)
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set table(stroke:none,inset:(x:5pt,y:5pt),align:left+top)
  show table.cell:set par(leading:1.8pt,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  set figure.caption(separator:[. ])
  show footnote.entry:e=>context if not query(<wnd-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<wnd-source-note>).any(x=>x.value==e.note.location()){e}
  set footnote.entry(separator:none)
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label,fresh:true)=if has(s(k)){if fresh{pagebreak(weak:true)};heading(numbering:none,label);s(k);parbreak()}
  let title()=block(width:100%,below:lead,sticky:true,strong(meta.title))
  let signatures()=if named{
    if authors.len()>0{authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join([, ]);parbreak()}
    for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
    for a in authors {
      if has(a.at("email",default:"")){field([Email (#a.name)],a.email)}
    }
    for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name)}
    for a in authors{if has(a.at("orcid",default:"")){field([ORCID (#a.name)],a.orcid)}}
    field([Correspondence address],m("correspondence_address"));field([Telephone],m("correspondence_phone"))

  }
  let details()={
    title();signatures();field([Article type],if m("article_type",d:"discovery")=="technology"{[Technology Advances]}else{[Discovery Express]});field([Word count],m("word_count"));field([Figures/tables],m("artwork_count"))
  }
  let abstract()={
    let pairs=(("abstract-objective",[Objective]),("abstract-approach",[Approach]),("abstract-results",[Results]),("abstract-innovation",[Innovation]),("abstract-conclusions",[Conclusion]))
    if has(s("abstract")) or pairs.any(p=>has(s(p.first()))){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in pairs{field(l,s(k))}
    }
    if has(s("trial-registration")){field([Trial registration],s("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  }
  let method-statements()={
    if has(safe("ethics")){field([Ethical approval],safe("ethics"))}
    if has(safe("consent-participate")){field([Informed consent],safe("consent-participate"))}
    if has(safe("eln-statement")){field([Electronic laboratory notebook],safe("eln-statement"))}
  }
  let decl(k,label)={
    heading(level:2,numbering:none,label)
    if has(safe(k)){safe(k)}else if named{[Not applicable]}else{[Withheld for anonymous review.]}
    parbreak()
  }
  let declarations()={
    if named{part("acknowledgements",[Acknowledgments])}
    pagebreak(weak:true);heading(numbering:none)[Author Contributions];if named{if has(s("author-contributions")){s("author-contributions")}}else{[Withheld for anonymous review.]};parbreak()
    pagebreak(weak:true);heading(numbering:none)[Statements and Declarations]
    decl("ethics",[Ethical considerations]);decl("consent-participate",[Consent to participate]);decl("consent-publication",[Consent for publication]);decl("conflict-of-interest",[Declaration of conflicting interest])
    pagebreak(weak:true);heading(level:2,numbering:none)[Author Confirmation];if has(safe("author-confirmation")){safe("author-confirmation")}else if not named{[Withheld for anonymous review.]};parbreak()
    pagebreak(weak:true);heading(level:2,numbering:none)[Author Disclosure and Ghostwriting];if has(safe("ghostwriting")){safe("ghostwriting")}else if not named{[Withheld for anonymous review.]};parbreak()
    pagebreak(weak:true);decl("funding",[Funding statement])
    pagebreak(weak:true);heading(numbering:none)[About the Authors];if named{if has(s("about-authors")){s("about-authors")}}else{[Withheld for anonymous review.]};parbreak()
    decl("data-availability",[Data availability])
    if has(safe("ai-disclosure")){heading(level:2,numbering:none)[Declaration of generative AI];safe("ai-disclosure");parbreak()}
    part("abbreviations",[Abbreviations and Acronyms])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true);heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true,special:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes,special:special))<wnd-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==table{[follows in the tables section.]}else{[supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none,special:special))<wnd-art> #if not only and markers{[Unnumbered table follows in the tables section.]}])
    if only{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<wnd-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,special:none)=context for (i,p) in query(<wnd-art>).map(m=>m.value).filter(v=>v.kind==kind and (special==none or v.special==special)).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      set par(leading:1.8pt,spacing:5pt)
      if label!=none{block(width:100%,sticky:true,label)}
      counter("wnd-note").update(0)
      {
        show footnote:f=>{counter("wnd-note").step();context{let n=numbering("a",counter("wnd-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<wnd-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<wnd-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{if label!=none{block(width:100%,label)}}
    }
    if not art-only{
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let body-parts=(("introduction",[Introduction]),("innovation",[Innovation]),("clinical-problem",[Clinical Problem Addressed]),("methods",[Materials and Methods]),("results",[Results]),("discussion",[Discussion]),("key-findings",[Key Findings]))
  let sections(only:false)={
    let body=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let tag(h)=if h.func()==heading and h.depth==1{let q=lower(number-text(h.body));if q in ("methods","methodology","materials and methods"){"methods"}else if q in ("clinical problem addressed","clinical problem"){"clinical-problem"}else if q in ("key findings","key messages"){"key-findings"}else{q}}
    let cuts=range(body.len()).filter(i=>body.at(i).func()==heading and body.at(i).depth==1)
    let groups=cuts.enumerate().map(p=>{let (j,i)=p;(head:body.at(i),items:body.slice(i+1,cuts.at(j+1,default:body.len())))})
    let prefix=if cuts.len()>0{cuts.first()}else{body.len()}
    let emitted-unknown=()
    let fresh-head(h,l)=if not only{pagebreak(weak:true);if h==none{heading(numbering:none,l)}else{h}}
    if has(s("innovation-figure")){capture(s("innovation-figure"),only:true,markers:false,special:true)}
    if prefix>0{capture(body.slice(0,prefix).join(),only:only)}
    for (k,l) in body-parts{
      let matches=groups.filter(g=>tag(g.head)==k)
      if matches.len()>0 or has(s(k)) or (k=="innovation" and has(s("innovation-figure"))) or (k=="methods" and ("ethics","consent-participate","eln-statement").any(x=>has(safe(x)))){
        fresh-head(if matches.len()>0{matches.first().head}else{none},l)
        if has(s(k)){capture(s(k),only:only)}
        for g in matches{capture(g.items.join(),only:only)}
        if k=="innovation" and has(s("innovation-figure")) and not only{if mode=="complete"{replay(image,graphics:true,special:true)}else{context for p in query(<wnd-art>).map(x=>x.value).filter(x=>x.special and x.kind==image){block(width:100%,[#p.supplement #p.n is supplied separately.])}}}
        if k=="methods" and not only{method-statements()}
      }
      for (i,g) in groups.enumerate(){if tag(g.head) not in body-parts.map(x=>x.first()) and i not in emitted-unknown and (i==0 or tag(groups.at(i - 1).head)==k){fresh-head(g.head,[]);capture(g.items.join(),only:only);emitted-unknown.push(i)}}
    }
    for (i,g) in groups.enumerate(){if tag(g.head) not in body-parts.map(x=>x.first()) and i not in emitted-unknown{fresh-head(g.head,[]);capture(g.items.join(),only:only)}}
  }
  let collect()={sections(only:true);capture({s("tables");s("figures")},only:true)}
  let supplied=has(s("supplementary"))
  let supplement()={
    set heading(numbering:none)
    heading(numbering:none,[Supplementary material])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    show figure.where(kind:image):set figure(supplement:[Figure],numbering:"S1")
    show figure.where(kind:table):set figure(supplement:[Table],numbering:"S1")
    if has(s("supplementary")){heading(level:2,numbering:none,[Supplementary material]);s("supplementary");parbreak()}
    
  }
  let appendix()=if has(s("appendix")){pagebreak(weak:true);part("appendix",[Supplementary material],fresh:false)}
  if mode in ("tables","figures","figure-legends"){
    heading(numbering:none,if mode=="tables"{[Tables]}else if mode=="figures"{[Figures]}else{[Figure legends]})
    collect()
    if mode=="tables"{replay(table)}else if mode=="figures"{replay(image,graphics:true,art-only:true)}else{replay(image);s("figure-legends")}
  }else if mode=="cover"{title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  else if mode=="title"{details()}
  else if mode=="supplement"{title();supplement();appendix()}
  else{
    details();pagebreak(weak:true);abstract();sections();capture({s("tables");s("figures")},markers:false);declarations();refs()
    if named {pagebreak(weak:true);heading(numbering:none)[Correspondence address];for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author],a.name);field([Institution],units(a).join("; "));field([Email],a.at("email",default:""))};field([Postal address],m("correspondence_address"));for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name)],a.present_address)}}}
    context if query(<wnd-art>).any(p=>p.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image);s("figure-legends");parbreak()}
    context if query(<wnd-art>).any(x=>x.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    if mode=="complete"{context if query(<wnd-art>).any(x=>x.value.kind==image and not x.value.special){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image,graphics:true,art-only:true,special:false)};if supplied{pagebreak(weak:true);supplement()};appendix();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
    else{if supplied or has(s("appendix")){[Supplementary material is supplied separately.];parbreak()};if named and (has(s("cover-letter")) or has(s("review-response"))){[Cover letter and response are supplied separately.];parbreak()}}
  }
}
