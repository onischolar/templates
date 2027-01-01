#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(table-align:left)
  let native-table-notes(body,note,after:none,index:none)={
    if index==none{counter("jaim-table-index").step()}
    context{
      let table-id=if index==none{counter("jaim-table-index").get().first()}else{index}
      counter("jaim-note").update(0)
      {
        show footnote:f=>{
          counter("jaim-note").step()
          context{
            let mark=numbering("a",counter("jaim-note").get().first())
            [#super(mark)#metadata((loc:f.location(),table:table-id,mark:mark,body:f.body))<jaim-table-note>]
          }
        }
        body
      }
      if after!=none{after}
      if note!=none{block(note)}
      context for item in query(<jaim-table-note>).filter(x=>x.value.table==table-id){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(5pt,weak:true)}
      native-table-notes(p.body,p.note,after:if p.above{none}else{p.captions})
    }else{oni-figure-layout(p)}
  })
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=m("document_mode",default:"main")
  let lead=8.7pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:bottom+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading.where(level:4):set text(weight:"regular",style:"italic")
  show heading.where(level:5):set text(weight:"regular")
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[ ])
  show figure.where(kind:image):set figure(supplement:[Fig.])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<jaim-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<jaim-art-source-note>).any(x=>x.value==e.note.location()){e}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let v=s(k)
    if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.body==label){heading(numbering:none,label)}
    v;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,strong(meta.title))}
  let signatures(details:true)=if named{
    if authors.len()>0{
      authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"))
    }
  }
  let details()={
    title();field([Article type:],if m("article_type")=="clinical"{[Original Research Article (Clinical)]}else{[Original Research Article (Experimental)]});signatures()
    if named{part("author-note",[Author notes]);part("group-authorship",[Group authorship]);part("acknowledgements",[Acknowledgments]);if has(s("conflict-of-interest")){part("conflict-of-interest",[Declaration of competing interests])}else if m("conflict_status")=="none"{field([Declaration of competing interests:],[The authors declare no competing interests.])}}
  }
  let abstract()={
    let parts=(("abstract-background",[Background]),("abstract-objectives",[Objectives]),("abstract-methods",[Materials and methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))

    if has(s("abstract")) or parts.any(p=>has(s(p.first()))){heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()};for (k,l) in parts{if has(s(k)){field([#l:],s(k))}}}
    if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let declaration(k,label)=if has(safe(k)){heading(level:2,numbering:none,label);safe(k);parbreak()}
  let declarations()={
    if has(safe("funding")){declaration("funding",[Funding])}else if named and m("funding_status")=="none"{field([Funding:],[This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    if not named {declaration("conflict-of-interest",[Declaration of competing interests])}
    if named and has(s("author-contributions")){part("author-contributions",[Author contributions])}
    declaration("data-availability",[Data availability]);declaration("code-availability",[Code availability]);declaration("materials-availability",[Materials availability]);declaration("consent-publication",[Consent for publication])
    if has(safe("ai-disclosure")){part(if named{"ai-disclosure"}else{"ai-disclosure-blind"},[Declaration of generative AI and AI-assisted technologies in the manuscript preparation process])}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let methods=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","material and methods"))
    let ethics()={if has(safe("ethics")){field([Ethics approval:],safe("ethics"))};if has(safe("consent")){field([Informed consent:],safe("consent"))};if has(safe("raw-material-authentication")){field([Authentication of raw drugs and formulations:],safe("raw-material-authentication"))}}
    
    if methods!=none{
      let next=nodes.slice(methods+1).position(e=>e.func()==heading and e.depth==1)
      let end=if next==none{nodes.len()}else{methods+1+next}
      nodes.slice(0,methods+1).join()
      nodes.slice(methods+1,end).join()
      ethics()
      nodes.slice(end).join()
    }else{
      nodes.join();parbreak()
      ethics()
    }
    s("tables");s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0);set heading(numbering:"A.1",supplement:[Appendix])
    let doc=s("appendix");let nodes=doc.at("children",default:(doc,));let ch=0
    for n in nodes{
      if n.func()==heading and n.depth==1{ch+=1;counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0);n}
      else{
        let a=calc.max(1,ch);set figure(numbering:i=>numbering("A.1",a,i));set math.equation(numbering:i=>[(#numbering("A.1",a,i))]);n
      }
    }
  }
  let supp()={
    title();signatures();heading(numbering:none,[Supplementary material]);[Journal of Ayurveda and Integrative Medicine];parbreak()
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);counter(math.equation).update(0)
    set figure(numbering:n=>"S"+str(n));set math.equation(numbering:"(S1)")
    if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  let cover()=if named{title();s("cover-letter");parbreak();if has(s("trial-registration")){field([Clinical trial registration:],s("trial-registration"))};signatures()}
  let artwork()={
    show heading:set heading(bookmarked:false,outlined:false)
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show table:none
    show figure.where(kind:table):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jaim-art-source-note>])}
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{pdf.artifact([#metadata((body:p.body,title:p.title,note:p.note,n:if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}))<jaim-art>])}
    }
    pdf.artifact({s("body");s("figures");appendix()})
  }
  let figure-file()={artwork();context for (i,p) in query(<jaim-art>).map(m=>m.value).enumerate(){
    if i>0{pagebreak(weak:true)};align(center,p.body);if p.n!=none{block(width:100%,[Fig. #p.n])};if p.title!=none{p.title};if p.note!=none{p.note}
  }}
  if mode=="author-details"{details()}
  else if mode=="cover"{cover()}
  else if mode=="figures"{figure-file()}
  else if mode=="supplement"{supp()}
  else{
    details();abstract()
    core-body();part("figure-legends",[Additional figure legends]);part("supplementary-description",[Supplementary information]);declarations();refs()
    appendix();if named{part("group-members",[Group members])}
    if mode=="complete" and named and has(s("cover-letter")){pagebreak(weak:true);cover()}
    if has(s("supplementary")){
      if mode=="complete"{pagebreak(weak:true);supp()}
      else{[Supplementary material is supplied separately.];parbreak()}
    }
  }
}
