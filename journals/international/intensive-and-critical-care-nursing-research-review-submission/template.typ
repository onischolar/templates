#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:center+bottom)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:18pt,below:8pt,sticky:true)
  set table(inset:(x:5pt,y:4pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
    set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<iccn-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<iccn-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[#a.name#if details and units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if details and has(a.at("present_address",default:"")){footnote(numbering:"1",[Present address (#a.name): #a.present_address])}]).join([, ]);parbreak()
    }
    if details{for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      for a in authors{field([Email (#a.name):],a.at("email",default:""));field([ORCID (#a.name):],a.at("orcid",default:""));}
      for a in authors.filter(a=>a.at("corresponding",default:false)){field([Corresponding author:],a.name)}
      field([Correspondence address:],m("correspondence_address"))
    }
  }
  let conflict()=if has(safe("conflict-of-interest")){safe("conflict-of-interest")}else if named and m("no_conflict",default:false){[The authors declare that they have no known competing financial interests or personal relationships that could have appeared to influence the work reported in this paper.]}else if not named{[Withheld for anonymous review.]}else{[Not provided.]}
  let details()={title();signatures();field([Manuscript word count:],m("word_count"));field([Abstract word count:],m("abstract_word_count"));field([Article type:],(quantitative:[Quantitative research],qualitative:[Qualitative research],systematic-review:[Systematic review],other-review:[Review]).at(m("article_type",default:"quantitative")))}
  let abstract()={
    let p=(("abstract-objectives",[Objectives:]),("abstract-design",[Design:]),("abstract-setting",[Setting:]),("abstract-methods",[Methods:]),("abstract-results",[Results:]),("abstract-conclusions",[Conclusions:]),("abstract-implications",[Implications for clinical practice:]))
    if has(s("abstract")) or p.any(x=>has(s(x.first()))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in p{field(l,s(k))}
      field([Trial registration:],safe("trial-registration"))
    }
    if not has(s("abstract-implications")) and not has(s("abstract")) and p.any(x=>has(s(x.first()))){field([Implications for clinical practice:],[])}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let method-disclosures()={
    parbreak()
    field([Ethical approval:],safe("ethics"));field([Informed consent:],safe("consent"));field([Trial details:],safe("trial-details"));
  }
  let body()={
    let doc=s("body")
    let entries=(("introduction",[Introduction]),("methods",[Methods]),("results",[Results]),("discussion",[Discussion]),("conclusions",[Conclusions]))
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let key(h)=if h.func()==heading and h.depth==1{let x=lower(number-text(h.body));if x=="introduction"{"introduction"}else if x.contains("method"){"methods"}else if x=="results"{"results"}else if x=="discussion"{"discussion"}else if x in ("conclusion","conclusions"){"conclusions"}else{none}}else{none}
    let seen=()
    for e in nodes{
      let k=key(e)
      if k!=none{for (j,l) in entries{if j==k{break};if j not in seen and not nodes.any(x=>key(x)==j) and (has(s(j)) or j=="methods" and ("ethics","consent","trial-details").any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()};seen.push(j)}}}
      e
      if k!=none and k not in seen{s(k);if k=="methods"{method-disclosures()};seen.push(k)}
    }
    for (j,l) in entries{if j not in seen and (has(s(j)) or j=="methods" and ("ethics","consent","trial-details").any(x=>has(safe(x)))){heading(numbering:none,l);s(j);if j=="methods"{method-disclosures()}}}
  }
  let capture(doc,only:false,markers:true)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<iccn-art>])
      if not only and markers{block(width:100%,[#f.supplement #if n!=none{n} #if f.kind==image{if mode=="main"{[is supplied separately.]}else{[appears in the figures section.]}}else{[appears in the tables section.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<iccn-art> #if not only and markers{[Unnumbered table appears in the tables section.]}])
    if only{
      set heading(outlined:false,bookmarked:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<iccn-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false)=context for (i,p) in query(<iccn-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("iccn-note").update(0)
      {
        show footnote:f=>{counter("iccn-note").step();context{let n=numbering("a",counter("iccn-note").get().first());[#super(n)#metadata((loc:f.location(),table:i,mark:n,body:f.body))<iccn-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<iccn-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(item.value.mark) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only{if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let material=s("appendix")
    let parts=material.at("children",default:(material,))
    let cuts=range(parts.len()).filter(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:parts.len())}else{parts.len()}
      counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        set heading(supplement:[Appendix],numbering:(..nums)=>if nums.pos().len()==1{letter}else{letter+"."+nums.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):e=>block(sticky:true,strong([Appendix #letter#if lower(number-text(e.body))!="appendix"{[. #e.body]}]))
        if cuts.len()==0{heading(level:1,[Appendix])}
        parts.slice(start,end).join()
      }
    }
    parbreak()
  }
  let supp()={
    title();signatures(details:false)
    heading(numbering:none,[Supporting information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplementary");if mode=="supplement"{refs()}
  }
  let declarations()={
    if has(safe("funding")){heading(numbering:none,[Funding source information]);safe("funding");parbreak()}
    if has(safe("ai-disclosure")){heading(numbering:none,[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process]);safe("ai-disclosure");parbreak()}
    if named{part("author-contributions",[CRediT authorship contribution statement])}
    if has(safe("ethics")) or has(safe("consent")){heading(numbering:none,[Ethics statement]);field([Ethics approval:],safe("ethics"));field([Informed consent:],safe("consent"))}
    if has(safe("data-availability")){heading(numbering:none,[Data availability]);safe("data-availability");parbreak()}
    heading(numbering:none,[Declaration of competing interest]);conflict();parbreak()
    if named{part("acknowledgements",[Acknowledgements])}
  }
  let cover()={title();if named{part("cover-letter",[Cover letter]);part("review-response",[Response to reviewers])}}
  if mode=="title"{details()}
  else if mode=="figures"{capture({body();s("tables");s("figures");appendix()},only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture({body();s("tables");s("figures");appendix()},only:true);replay(table)}
  else if mode=="figure-legends"{capture({body();s("tables");s("figures");appendix()},only:true);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover()}
  else{
    title();signatures();field([Manuscript word count:],m("word_count"));field([Abstract word count:],m("abstract_word_count"))
    abstract()
    capture(body())
    capture({s("tables");s("figures")},markers:false)
    if has(s("appendix")){pagebreak(weak:true);capture(appendix())}
    parbreak();declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<iccn-art>).any(m=>m.value.kind==table){pagebreak(weak:true);heading(numbering:none,[Tables]);replay(table)}
    context if query(<iccn-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
      pagebreak(weak:true)
      if mode=="complete"{replay(image,graphics:true);pagebreak(weak:true)}
      heading(numbering:none,[Figure captions]);replay(image);s("figure-legends");parbreak()
    }
    if has(s("supplementary")){if mode=="complete"{pagebreak(weak:true);supp()}else{[Supporting information is supplied separately.];parbreak()}}
    if mode=="complete" and named{if has(s("cover-letter")) or has(s("review-response")){pagebreak(weak:true);cover()}}
  }
}
