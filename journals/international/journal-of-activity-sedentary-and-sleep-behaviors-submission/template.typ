#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"",())
  let named=not meta.is_blind
  let safe(k)=s(if named{k}else{k+"-blind"})
  let part=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:18pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document",number-align:left) if part in ("main","complete")
  show figure:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:14pt,below:8.7pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1)).join(","))}#if a==contact{super("*")}#if has(a.at("present_address",default:"")){footnote([#if has(a.at("note",default:"")){[#a.note; ]}Present address: #a.present_address])}else if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #u])}
      if contact!=none{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name: #a.address])}
        if a!=contact and has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])}
      }
      pair([Correspondence address],g("correspondence_address"))
      s("contact-details")
      if has(s("group-authorship")){block(width:100%,[On behalf of #s("group-authorship")])}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    let a=s("appendix")
    let nodes=a.at("children",default:(a,))
    let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).depth==1)
    for i in range(calc.max(1,cuts.len())){
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let stop=cuts.at(i+1,default:nodes.len())
      counter(heading).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
        set figure(numbering:n=>numbering("A.1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
        if cuts.len()==0{heading(level:1)[Appendix]}
        nodes.slice(start,stop).join()
      }
    }
  }
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let data=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
    else{(body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
    let alt=f.at("alt",default:none)
    if alt==none{alt=data.body.at("alt",default:none)}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,alt:alt,..data))<jassb-art>])
  }
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:[],alt:i.at("alt",default:none)))<jassb-art>])
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<jassb-art>])
    show image:capture-image
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<jassb-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context{
    if not query(<jassb-hidden-note>).any(m=>m.value==e.note.location()) and not query(<jassb-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let table-body(body)=context{
    let start=here()
    counter("jassb-local-note").update(0)
    {
      show footnote:f=>{
        counter("jassb-local-note").step()
        context{
          let mark=numbering("a",counter("jassb-local-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<jassb-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<jassb-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let export-art(kind,legends:false)=context{
    let art=query(<jassb-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in art.enumerate(){
      if not legends and i > 0{pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){[#p.supplement #p.n. #p.title]}
      if not legends and kind==table and cap!=none{block(width:100%,sticky:true,cap)}
      if not legends{if kind==table{table-body(p.body)}else{align(center,p.body)}}
      if (legends or kind==image) and cap!=none{block(width:100%,cap)}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let abstract()={
    let pieces=(("abstract-background",[Background]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or pieces.any(p=>has(s(p.first()))) or has(s("trial-registration")){
      heading(numbering:none,outlined:false)[Abstract]
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,label) in pieces{if has(s(k)){pair(label,s(k))}}
      if has(s("trial-registration")){pair([Trial registration],s("trial-registration"))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let declarations()={
    let items=(("ethics",[Ethics approval and consent to participate]),("consent-publication",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors’ contributions]),("acknowledgements",[Acknowledgements]))
    let na=g("not_applicable_declarations").split(regex("\\s*;\\s*")).map(lower)
    heading(numbering:none,outlined:false)[Declarations]
    for (key,label) in items{
      heading(level:2,numbering:none,outlined:false,label)
      let value=safe(key)
      if has(value){value;parbreak()}
      else if named and key in na and not (key=="acknowledgements" and has(s("group-members"))){[Not applicable];parbreak()}
      if named and key=="acknowledgements" and has(s("group-members")){s("group-members");parbreak()}
    }
    section([Authors’ information],safe("authors-information"))
  }
  let body()={
    let doc=s("body")
    let ai=safe("ai-declaration")
    if not has(doc){section([AI use declaration],ai);return}
    let nodes=doc.at("children",default:(doc,))
    let method=nodes.position(e=>e.func()==heading and e.at("depth",default:1)==1 and e.body in ([Methods],[METHODS],[Materials and Methods],[Materials and methods]))
    if method!=none and has(ai){
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.at("depth",default:1)==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      nodes.slice(0,stop).join()
      section([AI use declaration],ai)
      nodes.slice(stop).join()
    }else{doc;section([AI use declaration],ai)}
  }
  let art-content()={body();s("tables");s("figures");appendix()}
  let supplement()={
    if has(s("supplementary")) or has(s("supplementary-caption")){
      section([Supplementary material],s("supplementary"))
      section([Supplementary captions],s("supplementary-caption"))
    }
  }
  if part in ("figures","captions"){
    source-art(art-content())
    export-art(image,legends:part=="captions")
    if part=="captions"{section([Additional figure captions],s("figure-legends"))}
    return
  }
  if part=="title-page"{title();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="supplement"{title();supplement();refs();return}
  title()
  abstract()
  {
    show figure.where(kind:image):f=>if part=="main"{capture-figure(f)}else{f}
    show image:i=>if part=="main"{capture-image(i)}else{i}
    art-content()
  }
  section([List of abbreviations],s("abbreviations"))
  declarations()
  refs()
  if part=="main"{
    context{
      let art=query(<jassb-art>).map(x=>x.value).filter(x=>x.kind==image)
      if art.len()>0{
        heading(numbering:none,outlined:false)[Figure legends]
        for p in art{
          if p.n!=none or has(p.title){block(width:100%,[#p.supplement #p.n. #p.title])}
          if has(p.translated){block(p.translated)}
          if has(p.note){block(p.note)}
          p.footnotes
          if has(p.alt) and (p.title==none or (p.title!=text(p.alt) and p.title.at("text",default:"")!=p.alt)){block([Alt text: #p.alt])}
        }
        block[Original figures are supplied as separate files.]
      }
    }
  }
  section([Additional figure captions],s("figure-legends"))
  if part=="complete"{
    supplement()
    if named{section([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
