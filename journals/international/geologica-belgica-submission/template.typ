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
  let main=part in ("main","revised","complete")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:1em)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"normal")
  show heading.where(level:4):set text(weight:"regular",style:"normal")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  set math.equation(numbering:"(1)",number-align:right)
  set footnote(numbering:"1")
  show table:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set par.line(numbering:"1",numbering-scope:"document") if main
  let section(l,v)=if has(v){heading(numbering:none,outlined:false,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let name(a)={
    let words=a.name.split(" ")
    if words.len()>1{words.slice(0,-1).join(" ")+" "+upper(words.last())}
    else{upper(a.name)}
  }
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:15.6pt,strong(meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #name(a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a==contact{super("*")}#if has(a.at("present_address",default:"")){footnote([#if has(a.at("note",default:"")){[#a.note; ]}Present address: #a.present_address])}else if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", ",last:" & "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      if contact!=none{pair([Corresponding author],[#contact.name #contact.at("email",default:"")])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name: #a.address])}
        if a!=contact and has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])}
      }
      pair([Correspondence address],g("correspondence_address"))
      s("contact-details")
      if has(s("group-authorship")){block(width:100%,[On behalf of #s("group-authorship")])}
    }
    pair([Running title],g("running_title"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    set par(first-line-indent:0pt)
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:0pt)}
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
      {
        set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
        show heading.where(level:1):h=>block(width:100%,sticky:true,strong([Appendix #letter. #if h.body!=[Appendix]{h.body}]))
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
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,alt:alt,..data))<gb-art>])
  }
  let capture-table(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<gb-art>])
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,note:none,translated:none,footnotes:[],alt:i.at("alt",default:none)))<gb-art>])
  let source-art(content)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):capture-figure
    show table:capture-table
    show image:capture-image
    show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
    show footnote:f=>context{pdf.artifact([#metadata(f.location())<gb-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:e=>context{
    if not query(<gb-hidden-note>).any(m=>m.value==e.note.location()) and not query(<gb-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let endnote(f)={
    counter("gb-endnote").step()
    context{
      let n=counter("gb-endnote").get().first()
      [ (#n)#metadata((n:n,loc:f.location(),body:f.body))<gb-note>]
    }
  }
  let notes()=context{
    let ns=query(<gb-note>)
    if ns.len()>0{
      heading(numbering:none,outlined:false)[Notes]
      for n in ns{block(width:100%,[(#n.value.n) #n.value.body])}
    }
  }
  let export-art(kind,legends:false)=context{
    let art=query(<gb-art>).map(x=>x.value).filter(x=>kind==none or x.kind==kind)
    for (i,p) in art.enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){[#p.supplement #p.n. #p.title]}
      if not legends{
        if p.kind==table{
          if cap!=none{block(width:100%,sticky:true,cap)}
          p.body
        }else{align(center,p.body)}
      }
      if legends or p.kind==table{
        if legends and cap!=none{block(width:100%,cap)}
        if has(p.translated){block(p.translated)}
        if has(p.note){block(p.note)}
        p.footnotes
        if p.kind==image and has(p.alt) and (p.title==none or (p.title!=text(p.alt) and p.title.at("text",default:"")!=p.alt)){block([Alt text: #p.alt])}
      }
    }
  }
  let art-content()={s("body");s("tables");s("figures");appendix()}
  if part in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    source-art(art-content())
    export-art(if part=="tables"{table}else if part=="figures"{image}else{none},legends:part=="captions")
    if part=="captions"{section([Additional captions],s("figure-legends"));section([English captions],s("english-captions"))}
    return
  }
  if part=="title-page"{title();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="supplement"{title();section([Supplementary material],s("supplementary"));section([Supplementary captions],s("supplementary-caption"));refs();return}
  title()
  if has(s("abstract")){block(width:100%,[#strong[ABSTRACT.] #s("abstract")])}
  if has(s("abstract-en")){block(width:100%,[#strong[ABSTRACT (English).] #s("abstract-en")])}
  if meta.keywords_list.len()>0{pair([KEYWORDS],meta.keywords_list.join(", "))}
  {
    show footnote:endnote
    if part=="revised"{
      show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
        capture-figure(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        block([#f.supplement#if n!=none{[ #n]} is supplied separately.])
      }
      show table:capture-table
      show image:i=>{capture-image(i);block[Image supplied separately.]}
      art-content()
    }else{art-content()}
  }
  if named{section([Group members],s("group-members"))}
  section([Data availability],safe("data-availability"))
  section([Ethics statement],safe("ethics-statement"))
  section([Author contributions],safe("author-contributions"))
  section([Competing interests],safe("competing-interests"))
  section([Funding],safe("funding"))
  section([AI declaration],safe("ai-declaration"))
  if named{section([Acknowledgements],s("acknowledgements"))}
  notes()
  refs()
  if part=="revised"{
    context if query(<gb-art>).len()>0{heading(numbering:none,outlined:false)[Artwork captions]}
    export-art(none,legends:true)
  }
  section([Additional captions],s("figure-legends"))
  section([English captions],s("english-captions"))
  if has(s("supplementary")) or has(s("supplementary-caption")){
    if part=="complete"{section([Supplementary material],s("supplementary"));section([Supplementary captions],s("supplementary-caption"))}
    else{block[Supplementary material is supplied separately.];section([Supplementary captions],s("supplementary-caption"))}
  }
  if named and has(s("cover-letter")){
    if part=="complete"{section([Cover letter],s("cover-letter"))}
    else{block[Cover letter is supplied separately.]}
  }
}
