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
  set page(paper:"a4",margin:1in,numbering:if mode=="figures"{none}else{"1"},number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(weight:"bold",size:12pt)
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  show figure.caption:set align(left)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(leading:lead)
  set figure.caption(separator:[. ])
  set footnote.entry(separator:none)
  show footnote.entry:e=>context if not query(<planta-table-note>).any(x=>x.value.loc==e.note.location()) and not query(<planta-source-note>).any(x=>x.value==e.note.location()){e}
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
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}
        #if details and has(a.at("orcid",default:"")){[ (ORCID: #a.orcid)]}
       ]).join([, ]);parbreak()
    }
    if details{
      for (i,u) in orgs.enumerate(){[#(i+1) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      for a in authors{if has(a.at("present_address",default:"")){field([Present address (#a.name):],a.present_address)}}
      field([Address:],m("correspondence_address"));field([Telephone:],m("correspondence_phone"));field([Fax:],m("correspondence_fax"));
    }
  }
  let details()={
    set par(leading:8.7pt,spacing:8.7pt)
    title();signatures()
    if named{part("author-note",[Author notes])}
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none,[Abstract]);s("abstract");parbreak()}
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join(", "))}
    if has(s("trial-registration")){field([Trial registration:],s("trial-registration"))}
    part("abbreviations",[Abbreviations])
  }
  let declaration(k,label)=if has(safe(k)){heading(numbering:none,label);safe(k);parbreak()}
  let declarations()={
    declaration("data-availability",[Data availability])
    if named{part("author-contributions",[Author Contributions]);part("acknowledgements",[Acknowledgments])}
    
    if has(safe("conflict-of-interest")){declaration("conflict-of-interest",[Conflicts of Interest])}else if named and m("conflict_status")=="none"{field([Conflict of Interest:],[The authors declare no conflict of interest.])}
  }
  let core-body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let ai()=if has(safe("ai-disclosure")){heading(level:2,numbering:none,[Use of artificial intelligence in the research]);safe("ai-disclosure");parbreak()}
    let ethics()=if has(safe("ethics")) or has(safe("consent")){heading(level:2,numbering:none,[Ethical considerations]);if has(safe("ethics")){field([Ethical approval:],safe("ethics"))};if has(safe("consent")){field([Consent:],safe("consent"))}}
    let starts=nodes.enumerate().filter(pair=>pair.last().func()==heading and pair.last().depth==1)
    let intro=[];let rd=[];let conclusion=[];let methods=[];let tail=[]
    if starts.len()==0{intro=nodes.join()}else{
      intro=nodes.slice(0,starts.first().first()).join()
      for (i,(idx,h)) in starts.enumerate(){
        let end=if i+1 < starts.len(){starts.at(i+1).first()}else{nodes.len()}
        let title=lower(number-text(h.body))
        let body=nodes.slice(idx,end)
        if title in ("methods","materials and methods","material and methods","methodology"){methods+=body.join()}
        else if title in ("results","discussion","results and discussion"){
          rd+=body.enumerate().map(((j,e)) =>if j > 0 and e.func()==heading{{show heading:h=>[ #strong(h.body) #parbreak() ];e}}else{e}).join()
        }else if title in ("conclusion","conclusions"){conclusion+={show heading.where(level:1):h=>[ #strong(h.body). ];body.join()}}
        else if title=="introduction"{intro+=body.join()}
        else{tail+=body.join()}
      }
    }
    intro;rd;conclusion;methods;ai();ethics();tail;part("supporting-information-description",[Supporting Information])
    s("tables");s("figures")
  }
  let clean-body()=core-body()
  let cover-letter()=if named{
    block(width:100%)[Editor-in-Chief, Planta Medica]
    title()
    s("cover-letter");parbreak()
    signatures()
  }
  let funding()=if has(safe("funding")){field([Funding:],safe("funding"))}else if named and m("funding_status")=="none"{field([Funding:],[No external funding was received.])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let capture(doc,only:false)={
    show:oni-figures
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let v=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:none)}else{p}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,supplement:f.supplement,n:n,body:v.body,title:v.title,translated:v.translated,note:v.note,footnotes:v.footnotes))<planta-art>])
      if not only{block(width:100%,[#f.supplement #if n!=none{n} #if mode=="complete" or f.kind==table{[appears after References.]}else{[is supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,supplement:[Table],n:none,body:t,title:none,translated:none,note:none,footnotes:none))<planta-art> #if not only{[Unnumbered table appears after References.]}])
    if only{
      show heading:set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<planta-source-note>])}
      doc
    }else{doc}
  }
  let replay(kind,graphics:false,art-only:false,legends-only:false)=context for (i,p) in query(<planta-art>).map(m=>m.value).filter(v=>v.kind==kind).enumerate(){
    if i>0 and (kind==table or graphics){pagebreak(weak:true)}
    let label=if p.n!=none{[*#p.supplement #p.n.* #p.title]}else{p.title}
    if kind==table and legends-only{if label!=none{block(width:100%,label)}}else if kind==table{
      if label!=none{block(width:100%,sticky:true,label)}
      counter("planta-note").update(0)
      {
        show footnote:f=>{counter("planta-note").step();context{let n=counter("planta-note").get().first();[#super(emph(numbering("a",n)))#metadata((loc:f.location(),table:i,mark:n,body:f.body))<planta-table-note>]}}
        p.body
      }
      if p.note!=none{block(p.note)}
      context for item in query(<planta-table-note>).filter(m=>m.value.table==i){block(width:100%,[#super(emph(numbering("a",item.value.mark))) #item.value.body])}
    }else{
      if graphics{align(center,p.body)}
      if art-only{if p.n!=none{block(width:100%,[*#p.supplement #p.n*])}}else{
        if label!=none{block(width:100%,label)}

      }
    }
    if not art-only and not (kind==table and legends-only){if p.translated!=none{block(p.translated)};if kind!=table and p.note!=none{block(p.note)};p.footnotes}
  }
  let supp()={
    details();abstract();funding();heading(numbering:none,[Supporting Information])
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>str(n)+"S")
    set math.equation(numbering:"(S1)")
    if has(s("appendix")){counter(heading).update(0);set heading(supplement:[Appendix],numbering:"A.1");s("appendix")};if has(s("supplementary")){s("supplementary");parbreak()}
    if mode=="supplement"{refs()}
  }
  if mode=="author-details"{details();abstract();funding()}
  else if mode=="figures"{capture(clean-body(),only:true);replay(image,graphics:true,art-only:true)}
  else if mode=="tables"{capture(clean-body(),only:true);replay(table)}
  else if mode=="captions"{capture(clean-body(),only:true);heading(numbering:none,[Legends for Figures]);replay(image);s("figure-legends")}
  else if mode=="supplement"{supp()}
  else if mode=="cover"{cover-letter()}
  
  else{
    if named{details()}else{title()}
    abstract();funding()
    if has(s("abstract")) and has(s("body")){pagebreak(weak:true)}
    capture(clean-body());declarations()
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    context if query(<planta-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){pagebreak(weak:true);heading(numbering:none,[Legends for Figures]);replay(image,graphics:mode=="complete");s("figure-legends")}
    context if query(<planta-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
    if mode=="complete"{
      if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);supp()}

      if named and has(s("cover-letter")){pagebreak(weak:true);cover-letter()}
    }else{
      
      if has(s("appendix")) or has(s("supplementary")){[Supporting information is supplied separately.];parbreak()}

    }
  }
}
