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
  let lead=15.6pt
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
    field([Article type],(original:[Original Article],review:[Review Article],technology:[New Technologies in Endourology],letter:[Letter to the Editor],response:[Author Response to Letter],case:[Exceptional Case Report]).at(kind))
    if named{
      field([Main text word count],m("word_count"))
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
      for a in authors{field([Present address (#a.name)],a.at("present_address",default:""))}
      if has(s("author-contacts")){s("author-contacts");parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      if c.len()>0 or has(m("correspondence_address")){
        heading(numbering:none,[Corresponding author])
        for a in c{field([Name],a.name);field([Email],a.at("email",default:""))}
        field([Mailing address],m("correspondence_address"))
        field([Telephone],m("correspondence_phone"))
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
  let social()=if named{title();part([Social media caption],s("social-caption"));field([Social media handle],m("social_handle"));part([Image],s("social-image"))}
  if mode=="social"{social();return}
  if mode=="graphical"{title();part([Graphical abstract],s("graphical-abstract"));return}
  if mode=="video"{title();part([Video],s("videos"));return}
  if mode=="title"{front();return}
  if mode=="supplement"{supp();return}
  if mode=="cover"{front();if named{part([Cover letter],s("cover-letter"));part([Writing assistance],s("third-party-assistance"))};return}
  front()
  let writing=has(s("body")) or has(s("abstract"))
  let first=(purpose:[Purpose],"background-objective":[Background and Objective],background:[Background],objective:[Objective]).at(m("abstract_opening",default:"purpose"))
  let methods=(materials:[Materials and Methods],methods:[Methods],patients:[Patients and Methods]).at(m("abstract_methods",default:"materials"))
  let bits=((("abstract-background","abstract-objectives"),first),(("abstract-methods",),methods),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
  let abstracts=has(s("abstract")) or bits.any(p=>p.first().any(k=>has(s(k)))) or has(safe("trial-registration"))
  if abstracts{
    if kind not in ("letter","response") or mode=="complete"{
      heading(numbering:none,[Abstract]);s("abstract");parbreak()
      for (ks,l) in bits{let v=ks.map(s).filter(has).join([ ]);field(l,v)}
      field([Clinical trial registration],safe("trial-registration"))
    }else{[This article type does not include an abstract. The complete manuscript retains it.];parbreak();field([Clinical trial registration],safe("trial-registration"))}
  }
  if meta.keywords_list.len()>0{field([Keywords],meta.keywords_list.join("; "))}
  let body=s("body")
  if has(body){
    let nodes=body.at("children",default:(body,))
    let in-methods=false;let printed=false
    for x in nodes{
      if x.func()==heading and x.depth==1{
        if in-methods and not printed{field([Stone-free reporting criteria],s("stone-free-reporting"));printed=true}
        in-methods=lower(number-text(x.body)) in ("methods","materials and methods","patients and methods","materials & methods")
      }
      x
    }
    if not printed and has(s("stone-free-reporting")){if not in-methods{heading[Methods]};field([Stone-free reporting criteria],s("stone-free-reporting"))}
  }else if has(s("stone-free-reporting")){heading[Methods];field([Stone-free reporting criteria],s("stone-free-reporting"))}
  if named{
    part([Acknowledgments],s("acknowledgements"));part([Writing assistance],s("third-party-assistance"))
    part([Author Contributions],s("author-contributions"),required:writing)
  }
  if writing or ("ethics","consent","consent-publication","competing-interests","funding","data-availability").any(k=>has(safe(k))){
    heading(numbering:none,[Statements and Declarations])
    declaration([Ethical considerations],"ethics")
    declaration([Consent to participate],"consent")
    declaration([Consent for publication],"consent-publication")
    declaration([Declaration of conflicting interest],"competing-interests")
    declaration([Funding statement],"funding")
    declaration([Data availability],"data-availability")
  }
  part([Generative AI declaration],safe("ai-declaration"))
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
    if named and (has(s("social-caption")) or has(s("social-image")) or has(m("social_handle"))){pagebreak(weak:true);social()}
    if has(s("graphical-abstract")){pagebreak(weak:true);part([Graphical abstract],s("graphical-abstract"))}
    if has(s("videos")){pagebreak(weak:true);part([Video],s("videos"))}
    if has(s("supplementary")){pagebreak(weak:true);part([Supplementary material],s("supplementary"))}
    if named and has(s("cover-letter")){pagebreak(weak:true);part([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){[Supplementary material is supplied separately.];parbreak()}
    if named and (has(s("social-caption")) or has(s("social-image")) or has(m("social_handle"))){[The social media caption and image are supplied separately.];parbreak()}
    if has(s("graphical-abstract")){[The graphical abstract is supplied separately.];parbreak()}
    if has(s("videos")){[The video information is supplied separately.];parbreak()}
    if named and has(s("cover-letter")){[The cover letter is supplied separately.];parbreak()}
  }
}
