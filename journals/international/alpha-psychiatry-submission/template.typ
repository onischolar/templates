#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let p(k)=has(s(k))
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let mode=m("document_part",default:"main")
  let kind=m("article_type",default:"original")
  let typ=(original:"Original Article",protocol:"Study Protocol",review:"Review",systematic:"Systematic Review",short:"Short Communication",letter:"Letter to the Editor",editorial:"Editorial",expert:"Expert Opinion",debate:"Debate").at(kind,default:"Original Article")
  let named=not meta.is_blind
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(x:19.05mm,y:25.4mm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:10.5pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  let lead=3.99pt
  set par(leading:lead,spacing:lead,justify:true,first-line-indent:(amount:21pt,all:true))
  set heading(numbering:"1.1.")
  show heading:set par(first-line-indent:0pt)
  show heading:set block(above:12pt,below:8pt,sticky:true)
  show heading:set text(weight:"regular",size:10.5pt)
  show heading.where(level:1):set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic",size:10.5pt)
  show heading.where(level:3):set text(style:"italic",size:10.5pt)
  show heading.where(level:4):set text(style:"italic",size:10.5pt)
  show table:set par.line(numbering:none)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:9pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show footnote:f=>{counter("ap-inline-note").step();context{[#super(str(counter("ap-inline-note").get().first())) (#f.body)]}}
  set footnote.entry(clearance:0pt,gap:0pt,separator:none)
  show footnote.entry:e=>[]
  let field(label,v)=if has(v){block(width:100%,[#strong(label) #v])}
  let headingpart(label,k,mandatory:false,v:none)=if p(k) or mandatory or has(v){heading(numbering:none,label);if p(k){s(k)}else if has(v){v};parbreak()}
  let title()={
    block(width:100%,typ)
    if has(meta.title){block(width:100%,above:12pt,below:12pt,sticky:true,text(size:18pt,weight:"bold",meta.title))}
    field([Running title:],m("running_title"))
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let aff(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let cs=people.filter(a=>a.at("corresponding",default:false))
    if cs.len()==0{let es=people.filter(a=>has(a.at("email",default:"")));cs=es.slice(0,calc.min(1,es.len()))}
    if people.len()>0{block(width:100%,strong(people.map(a=>[#a.name#if aff(a).len()>0{super(aff(a).map(u=>str(units.position(v=>v==u)+1)).join(","))}#if a.at("equal_contribution",default:false){super("†")}#if a in cs{super("*")}]).join([, ])))}
    {
      set text(size:9pt)
      for (i,u) in units.enumerate(){block([#super(str(i+1)) #u])}
      for a in cs{field([\*Correspondence:],a.name);field([Email:],a.at("email",default:""))}
      field([Postal address:],m("correspondence_address"));field([Tel:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"))
      for a in people{if has(a.at("orcid",default:"")){field([ORCID (#a.name):],a.orcid)};if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      if people.any(a=>a.at("equal_contribution",default:false)){block([† These authors contributed equally.])}
      if p("equal-contribution"){s("equal-contribution");parbreak()}
      if p("contact-details"){s("contact-details");parbreak()}
    }
  }
  let counts()={for (k,label) in (("body_words",[Word count:]),("abstract_words",[Abstract word count:]),("figure_count",[Number of figures:]),("table_count",[Number of tables:])){field(label,m(k))}}
  let abstract()={
    let structured=kind in ("original","protocol","systematic","short")
    let allowed=kind not in ("letter","editorial","debate") or mode=="complete"
    let ordinary=(("Background/Objective","abstract-background"),("Methods","abstract-methods"),("Results","abstract-results"),("Conclusion","abstract-conclusion"))
    let protocol=(("Background","abstract-background"),("Methods and Analysis","abstract-methods-analysis"),("Ethics and Dissemination","abstract-ethics-dissemination"))
    let parts=if kind=="protocol"{protocol+ordinary.filter(x=>x.at(1)!="abstract-background")}else{ordinary+protocol.filter(x=>x.at(1)!="abstract-background")}
    let available=parts.any(x=>p(x.at(1))) or p("abstract") or has(safe("trial-registration")) or has(safe("data-identifier"))
    if available and allowed{
      heading(numbering:none)[Abstract]
      if p("abstract"){s("abstract");parbreak()}
      for (label,k) in parts{if p(k){if structured{field([#label:],s(k))}else{s(k);parbreak()}}}
      field([Clinical Trial Registration:],safe("trial-registration"))
      field([Repository data identifier:],safe("data-identifier"))
    }else if available{[This article type does not include an abstract. The complete manuscript retains it.];parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
    if p("main-points") and allowed{heading(numbering:none)[Main Points];s("main-points");parbreak()}
    else if p("main-points"){[This article type does not include main points. The complete manuscript retains them.];parbreak()}
  }
  let declarations()={
    headingpart([Availability of Data and Materials],"availability",v:safe("availability"))
    if named{headingpart([Author Contributions],"author-contributions",mandatory:true)}
    headingpart([Ethics Approval and Consent to Participate],if named{"ethics"}else{"ethics-blind"},mandatory:true,v:if m("no_ethics",default:false){[Not applicable.]})
    if named{
      headingpart([Acknowledgment],"acknowledgements",mandatory:true,v:if m("no_ack",default:false){[Not applicable.]})
      headingpart([Funding],"funding",mandatory:true,v:if m("no_funding",default:false){[This research received no external funding.]})
    }
    headingpart([Conflicts of Interest],if named{"conflicts"}else{"conflicts-blind"},mandatory:true,v:if m("no_conflicts",default:false){if people.len()==1{[The author declares there are no conflicts of interest.]}else{[The authors declare there are no conflicts of interest.]}})
    headingpart([Declaration of AI and AI-assisted Technologies in the Writing Process],if named{"ai-declaration"}else{"ai-declaration-blind"})
  }
  let refs()=if p("bibliography") or p("bib_manual"){
    heading(numbering:none)[References and Notes]
    if p("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,append:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let q=oni-parts(f)
      let v=if q==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{q}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let label=if f.kind==image{[Fig.]}else{[Table]}
      pdf.artifact([#metadata((kind:f.kind,label:label,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<ap-art>])
      if not only{block(width:100%,align(left,[#label #n supplied #if f.kind==image{[separately.]}else{[after references.]}]))}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,label:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:[]))<ap-art> #if not only{[Unnumbered table follows the references.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show heading:h=>if append and h.depth==1{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)}
      show footnote:f=>[]
      doc
    }else{doc}
  }
  let artwork(kind,graphics:false,caption-only:false)=context{
    for (i,r) in query(<ap-art>).map(x=>x.value).filter(v=>v.kind==kind).enumerate(){
      set par(first-line-indent:0pt)
      if kind==table{
        if r.title!=none or r.n!=none{block(width:100%,sticky:true,below:4pt,align(center,text(size:9pt,weight:"bold",[#r.label #r.n. #r.title])))}
        counter("ap-table-note").update(0)
        {
          set par.line(numbering:none)
          show footnote:f=>{counter("ap-table-note").step();context{let n=counter("ap-table-note").get().first();[#super(str(n))#metadata((index:i,mark:n,body:f.body))<ap-table-note>]}}
          r.body
        }
        context for item in query(<ap-table-note>).filter(m=>m.value.index==i){block(width:100%,text(size:8pt,[#super(str(item.value.mark)) #item.value.body]))}
      }else{
        if graphics{align(center,r.body)}
        if r.title!=none or r.n!=none{block(width:100%,above:4pt,text(size:9pt,[#strong([#r.label #r.n.]) #r.title]))}
      }
      r.translated;if r.note!=none{r.note};r.footnotes;parbreak()
    }
  }
  let appendix(only:false)=if p("appendix"){
    let a=s("appendix")
    counter(heading).update(0)
    set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{[Appendix #numbering("A",ns.pos().first())]}else{numbering("A.1",..ns.pos())})
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);h}
    set figure(numbering:n=>numbering("A.1",counter(heading).get().first(),n))
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    capture({if not a.at("children",default:(a,)).any(h=>h.func()==heading and h.depth==1){heading[Additional material]};a},only:only,append:true)
  }
  let body()={s("body");s("tables");s("figures")}
  let graphical()=if p("graphical-abstract"){set figure(numbering:none);headingpart([Graphical Abstract],"graphical-abstract")}
  let supplement()={
    set page(numbering:none)
    title();headingpart([Supplementary Material],"supplement-description")
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    s("supplement")
    if mode=="supplement"{refs()}
  }
  if mode=="title"{title();identity();counts();declarations()}
  else if mode=="cover"{if named{title();identity();headingpart([Cover Letter],"cover-letter")}}
  else if mode=="supplement"{supplement()}
  else if mode in ("figures","captions"){
    capture(body(),only:true);appendix(only:true)
    heading(numbering:none)[Figure Legends]
    artwork(image,graphics:mode=="figures");s("figure-legends")
    if mode=="figures"{graphical()}
  }else{
    {
    set par.line(numbering:"1",numbering-scope:"document") if m("line_numbers",default:false)
    title();identity();counts();abstract()
    capture(body())
    headingpart([Abbreviations],"abbreviations")
    appendix()
    declarations()
    if p("notes"){headingpart([Notes],"notes")}
    refs()
    }
    artwork(table);headingpart([Table Legends],"table-legends")
    context{if query(<ap-art>).any(x=>x.value.kind==image) or p("figure-legends"){heading(numbering:none)[Figure Legends];artwork(image,graphics:mode=="complete");s("figure-legends");parbreak()}}
    if mode=="complete"{graphical();if p("supplement") or p("supplement-description"){supplement()};if named{headingpart([Cover Letter],"cover-letter")}}
    else{if p("graphical-abstract"){block([The graphical abstract is supplied as a separate illustration.])};if p("supplement") or p("supplement-description"){headingpart([Supplementary Material],"supplement-description");block([Supplementary material is supplied separately.])};if named and p("cover-letter"){block([The cover letter is supplied separately.])}}
  }
}
