#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"complete")
  let size=12pt
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1")
  set text(font:latin-serif,size:size,top-edge:1em,bottom-edge:0pt,lang:"en",region:"AU")
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:2):set text(weight:"regular",style:"italic")
  show heading.where(level:3):set text(weight:"regular")
  show heading.where(level:3): h=>block(sticky:true,underline(h.body))
  set math.equation(numbering:"(1)")
  set figure(gap:6pt)
  set table(stroke:(x:none,y:.45pt),align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show footnote.entry:f=>context{if not query(<th-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<th-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let symbol(n)=numbering("a",n)
  let table-body(body)=context{
    let start=here()
    counter("th-table-note").update(0)
    {
      show footnote:f=>{
        counter("th-table-note").step()
        context{
          let mark=symbol(counter("th-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<th-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<th-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:size,weight:"bold",meta.title))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let affs=au.map(units).flatten().dedup()
  let identity()=if named and au.len()>0{
    block(width:100%,below:6pt,sticky:true,au.map(a=>[#a.name#if has(a.at("degree",default:"")){[, #a.degree]}#if units(a).len()>0{super(units(a).map(u=>numbering("a",affs.position(x=>x==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}]).join(", "))
    for (i,u) in affs.enumerate(){block([#super(numbering("a",i+1)) #u])}
    let equal=au.filter(a=>a.at("equal_contribution",default:false))
    if equal.len()>0{block([#equal.map(a=>a.name).join(", ",last:" and ") contributed equally to this work.])}
    for a in au{
      for (label,v) in (([Position],a.at("position",default:"")),([Department],a.at("department",default:"")),([Email],a.at("email",default:"")),([ORCID],a.at("orcid",default:"")),([Address],a.at("address",default:"")),([Author note],a.at("note",default:""))){
        if has(v){block([#a.name, #label: #v])}
      }
    }
  }
  let sec(label,k)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let field(label,k)=if has(g(k)){block([#strong(label): #g(k)])}
  let safe(k)=if named{k}else{k+"-blind"}
  let titlepage()={
    title();identity()
    field([Article type],"article_type")
    if named{
      field([Collaborative author group],"consortium_name")
      let corresponding=au.filter(a=>a.at("corresponding",default:false))
      if corresponding.len()==0{let e=au.filter(a=>has(a.at("email",default:"")));corresponding=e.slice(0,calc.min(1,e.len()))}
      for a in corresponding{block([*Corresponding author:* #a.name]);if has(a.at("email",default:"")){block([*Email:* #a.email])}}
      field([Correspondence address],"correspondence_address")
      field([Telephone],"correspondence_phone")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead,hanging-indent:6mm)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context{
      counter(math.equation).update(0)
      block(width:100%,sticky:true,[Appendix #counter(heading).display("A"). #h.body])
    }
    set math.equation(numbering:n=>[(#numbering("A.1",counter(heading).get().first(),n))])
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:n=>context numbering("A.1",counter(heading).get().first(),n))
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    a
  }
  let capture(content,visible:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<th-art>])
      if visible{block(width:100%,align(center,[#if f.kind==table{[Table #n at end of manuscript]}else{if mode=="complete"{[Figure #n supplied in the complete copy.]}else{[Figure #n supplied separately]}}]))}
    }
    show table:tab=>{
      pdf.artifact([#metadata((kind:table,n:none,body:tab,title:none,note:none,translated:none,footnotes:none))<th-art>])
      if visible{block(width:100%,align(center,[Table at end of manuscript]))}
    }
    if not visible{
      set heading(bookmarked:false,outlined:false)
      show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(pagebreak).or(raw).or(quote).or(line).or(rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<th-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let replay(kind,images:false,captions:true)=context{
    let items=query(<th-art>).map(m=>m.value).filter(x=>x.kind==kind)
    for (i,x) in items.enumerate(){
      let cap=if has(x.title){block(width:100%,above:lead,below:lead,sticky:true,[#strong[#if kind==table{[Table]}else{[Figure]} #x.n.] #x.title])}
      if kind==table{cap;table-body(x.body)}
      else{if images{if mode=="figures" and i>0{pagebreak(weak:true)};block(sticky:true,align(center,x.body))};if captions{cap}}
      if captions and has(x.note){x.note;parbreak()}
      if captions and has(x.translated){x.translated}
      if captions and has(x.footnotes){x.footnotes}
    }
  }
  let body()={
    let parts=if has(s("body")){s("body").at("children",default:(s("body"),))}else{()}
    let method=parts.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)).contains("method"))
    let stat=parts.position(e=>e.func()==heading and lower(number-text(e.body))=="statistical methods")
    let extra()={
      if has(s(safe("ethics-statement"))){block([*Ethical approval:* #s(safe("ethics-statement"))])}
      if has(s(safe("consent"))){block([*Informed consent:* #s(safe("consent"))])}
      field([Trial registration],"trial_registration")
    }
    let needed=has(s("statistical-methods")) or has(s(safe("ethics-statement"))) or has(s(safe("consent"))) or has(g("trial_registration"))
    set heading(numbering:"1.1")
    if needed{
      if method==none{
        let cut=parts.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("results","discussion","conclusion","conclusions"))
        let end=if cut==none{parts.len()}else{cut}
        parts.slice(0,end).join();heading[Methods];extra();if has(s("statistical-methods")){heading(level:2)[Statistical methods];s("statistical-methods")};parts.slice(end).join()
      }else{
        let cut=range(method+1,parts.len()).find(i=>parts.at(i).func()==heading and parts.at(i).depth==1)
        let end=if cut==none{parts.len()}else{cut}
        if stat!=none and stat>method and stat < end and has(s("statistical-methods")){
          parts.slice(0,stat+1).join();s("statistical-methods");parts.slice(stat+1,end).join();extra();parts.slice(end).join()
        }else{parts.slice(0,end).join();extra();if has(s("statistical-methods")){heading(level:2)[Statistical methods];s("statistical-methods")};parts.slice(end).join()}
      }
    }else{parts.join()}
  }
  if mode=="conflict"{title();identity();if has(s(safe("competing-interests"))){sec([Declaration of competing interests],safe("competing-interests"))}else if named and g("no_conflict",d:false){block([The authors declare no competing interests.])};return}
  if mode=="cover"{title();identity();if named{sec([Cover letter],"cover-letter")};return}
  if mode=="supplement"{title();identity();sec([Supplementary material],"supplement");return}
  if mode in ("figures","tables"){
    set heading(bookmarked:false,outlined:false)
    show footnote.entry:none
    set footnote.entry(separator:none)
    capture({body();s("figures");s("tables");appendix()},visible:false)
    if mode=="figures"{replay(image,images:true,captions:false)}else{replay(table)}
    return
  }
  titlepage()
  sec([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  capture({body();s("figures");s("tables")})
  capture(appendix())
  if named{sec([Author contributions],"author-contributions")}
  sec([Data availability statement],safe("data-availability"))
  if has(s(safe("competing-interests"))){sec([Declaration of competing interests],safe("competing-interests"))}else if named and g("no_conflict",d:false){block([*Declaration of competing interests:* None declared.])}
  if named{
    if has(s("funding")){sec([Funding],"funding")}else if g("no_funding",d:false){block([*Funding:* This research did not receive any specific grant from funding agencies in the public, commercial, or not-for-profit sectors.])}
    sec([Role of the sponsor],"sponsor-role")
  }
  sec([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],safe("ai-declaration"))
  if named{sec([Acknowledgments],"acknowledgements")}
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  context if query(<th-art>).any(m=>m.value.kind==image) or has(s("figure-legends")) or has(s("video-legends")){
    pagebreak(weak:true)
    heading(numbering:none,[Figure legends])
    replay(image,images:false)
    if has(s("figure-legends")){s("figure-legends")}
    sec([Video legends],"video-legends")
  }
  context if query(<th-art>).any(m=>m.value.kind==table){
    pagebreak(weak:true)
    replay(table)
  }
  if mode=="complete"{
    context if query(<th-art>).any(m=>m.value.kind==image){pagebreak(weak:true);replay(image,images:true,captions:false)}
    if has(s("supplement")){pagebreak(weak:true);sec([Supplementary material],"supplement")}
    if named and has(s("cover-letter")){pagebreak(weak:true);sec([Cover letter],"cover-letter")}
  }else{
    if has(s("supplement")){block([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
  }
}
