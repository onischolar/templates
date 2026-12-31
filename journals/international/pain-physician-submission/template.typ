#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:)) = {
  show: oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let kind=m("article_type",default:"original")
  let lead=8.7pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  show figure.caption:set par(leading:lead)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let title()=if has(meta.title){block(width:100%,sticky:true,text(weight:"bold",size:16pt,meta.title))}
  let field(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(label,v,required:false)=if has(v) or required{
    heading(numbering:none,label)
    if has(v){v;parbreak()}
  }
  let front()={
    title()
    field([Article type],(original:[Original Research],randomized:[Randomized Trial],observational:[Observational Study],diagnostic:[Diagnostic Accuracy Study],cost:[Cost Effectiveness Study],guideline:[Clinical Guideline],systematic:[Systematic Review / Meta-Analysis],narrative:[Narrative Review],policy:[Health Policy Manuscript],ethics:[Ethics Manuscript],perspective:[Perspective],editorial:[Editorial],letter:[Letter to the Editor]).at(kind))
    field([Main text word count],m("word_count"));field([Abstract word count],m("abstract_word_count"))
    if named{
      let affiliations(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let orgs=authors.map(affiliations).flatten().dedup()
      if authors.len()>0{
        authors.map(a=>[
          #a.name
          #if affiliations(a).len()>0{super(affiliations(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
          #if a.at("corresponding",default:false){super("*")}
        ]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        if ("email","orcid","address","phone").any(k=>has(a.at(k,default:""))){
          [#a.name — #a.at("email",default:"") #a.at("orcid",default:"") #a.at("address",default:"") #a.at("phone",default:"")]
          parbreak()
        }
      }
      field([Academic degrees],m("author_qualifications"))
      for a in authors{field([Present address (#a.name)],a.at("present_address",default:""))}
      if has(s("author-contacts")){s("author-contacts");parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      c=c.slice(0,calc.min(1,c.len()))
      if c.len()>0 or has(m("correspondence_address")){
        heading(numbering:none,[Corresponding author])
        for a in c{field([Name],a.name);field([Email],a.at("email",default:""))}
        field([Mailing address],m("correspondence_address"))
        field([Telephone],m("correspondence_phone"));field([Fax],m("correspondence_fax"))
      }
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let supp()={
    title()
    part([Supplementary material],s("supplementary"))
    refs()
  }
  let declaration(label,k)={
    heading(level:2,numbering:none,label)
    if has(safe(k)){safe(k)}else{[Not applicable]}
    parbreak()
  }
  let title-fields()={
    front()
    if named{
      part([Funding],s("funding"));part([Corporate sponsorship],s("sponsorship"));part([Author agreement],s("author-agreement"));part([Conflict of Interest],s("competing-interests"));part([Disclaimer],s("disclaimer"))
    }
  }
  if mode=="ai-form"{title();if named{part([Artificial Intelligence Disclosure],s("ai-declaration"))}else{part([Artificial Intelligence Disclosure],s("ai-declaration-blind"))};return}
  if mode=="title"{title-fields();return}
  if mode=="supplement"{supp();return}
  if mode=="cover"{title-fields();if named{part([Cover letter],s("cover-letter"))};return}
  front()
  let writing=has(s("body")) or has(s("abstract"))
  field([Corporate sponsorship],safe("sponsorship"))
  field([Disclaimer],safe("disclaimer"))
  let bits=((("abstract-background",),[Background]),(("abstract-objectives",),[Objectives]),(("abstract-study-design",),[Study Design]),(("abstract-setting",),[Setting]),(("abstract-methods",),[Methods]),(("abstract-patients",),[Patients]),(("abstract-intervention",),[Intervention]),(("abstract-measurement",),[Measurement]),(("abstract-results",),[Results]),(("abstract-limitations",),[Limitations]),(("abstract-conclusions",),[Conclusion]))
  let abstracts=has(s("abstract")) or bits.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration")) or has(safe("abstract-irb"))
  if abstracts{
    if kind not in ("letter","editorial") or mode=="complete"{
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (ks,l) in bits{let v=ks.map(s).filter(has).join([ ]);field(l,v)}
      field([IRB approval],safe("abstract-irb"));field([Clinical trial registration],safe("trial-registration"))
    }else{[This article type does not require an abstract. The complete manuscript retains it.];parbreak();field([Clinical trial registration],safe("trial-registration"));field([IRB approval],safe("abstract-irb"))}
  }
  if meta.keywords_list.len()>0{field([Key words],meta.keywords_list.join("; "))}
  let body=s("body")
  let ethical()={field([IRB approval],safe("irb-approval"));field([Ethical considerations],safe("ethics"));field([Informed consent],safe("consent"));field([Consent for publication],safe("consent-publication"))}
  let et=("irb-approval","ethics","consent","consent-publication").any(k=>has(safe(k)))
  if has(body){
    let nodes=body.at("children",default:(body,));let in-methods=false;let printed=false
    for x in nodes{
      if x.func()==heading and x.depth==1{
        if in-methods and not printed{ethical();printed=true}
        in-methods=lower(number-text(x.body)) in ("methods","materials and methods","patients and methods","materials & methods")
      }
      x
    }
    if et and not printed{if not in-methods{heading[Methods]};ethical()}
  }else if et{heading[Methods];ethical()}
  part([Flow diagram],s("flow-diagram"))
  if named{part([Acknowledgments],s("acknowledgements"))}
  if named{part([Author Contributions],s("author-contributions"))}else{part([Author Contributions],s("author-contributions-blind"))}
  part([Funding],safe("funding"))
  part([Role of Sponsor],safe("role-of-sponsor"))
  part([Conflict of Interest],safe("competing-interests"))
  part([Data sharing statement],safe("data-availability"))
  part([Artificial Intelligence Disclosure],safe("ai-declaration"))
  refs()
  if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,above:lead+4pt,below:lead,strong([Appendix #numbering("A",calc.max(1,counter(heading).get().first())). #h.body]))
    set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    s("appendix")
  }
  part([Tables],s("tables"))
  part([Figures],s("figures"))
  part([Figure legends],s("figure-legends"))
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);part([Supplementary material],s("supplementary"))}
    if named and (has(s("cover-letter")) or has(s("author-agreement"))){pagebreak(weak:true);part([Cover letter],s("cover-letter"));part([Author agreement],s("author-agreement"))}
  }else{
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if named and (has(s("cover-letter")) or has(s("author-agreement"))){[The cover letter and author agreement are supplied separately.];parbreak()}
  }
}
