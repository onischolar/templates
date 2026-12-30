#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults
  show: oni-figures
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let mode=g("document_part",d:"main")
  let lead=5pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:11pt,lang:meta.lang_code,top-edge:.85em,bottom-edge:-.15em)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:"1.1")
  show heading:set text(size:11pt,weight:"bold")
  show heading:set block(above:18pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set math.equation(numbering:"(1)")
  set figure(gap:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show table:set text(size:11pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:11pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(title,c)=if has(c){heading(numbering:none,title);c;parbreak()}
  let pair(title,c)=if has(c){[*#title:* #c];parbreak()}
  let units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let title-page()={
    block(sticky:true,text(size:16pt,weight:"bold",meta.title))
    if named{
      let by=authors.map(a=>{
        let v=units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(",")
        [#a.name#if v!=""{super(v)}#if a.at("corresponding",default:false){super("*")}]
      }).join(", ")
      block(sticky:true,by)
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in authors{
        if has(a.at("email",default:"")){pair([Email],link("mailto:"+a.email,a.email))}
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])}
        if has(a.at("present_address",default:"")){footnote(numbering:_=>"",[#a.name — Present address: #a.present_address])}
        for (k,label) in (("address",[Postal address]),("note",[Author note])){
          if has(a.at(k,default:"")) and a.at(k) not in units(a){pair(label,[#a.name — #a.at(k)])}
        }
      }
      for k in ("title-note","author-note","present-address"){if has(s(k)){s(k);parbreak()}}
    }
    let entries=(("data-availability","data-availability-blind",[Data Availability Statement]),("funding","funding-blind",[Funding]),("competing-interests","competing-interests-blind",[Conflict of Interest]),("ethics","ethics-blind",[Ethics Approval]),("permission","permission-blind",[Permission to Reproduce Material]))
    for (p,q,lab) in entries {
      let v=s(if named{p}else{q})
      if has(v){pair(lab,v)}else if p=="competing-interests"{heading(numbering:none,lab)}
    }
  }
  let toc()={
    heading(numbering:none)[Graphical Table of Contents]
    if meta.title!=""{block(strong(meta.title))}
    if named and authors.len()>0{
      block(authors.map(a=>[#a.name#if a.at("corresponding",default:false){super("*")}]).join(", "))
    }
    if has(s("toc-text")){s("toc-text");parbreak()}
    if has(s("toc-graphic")){show figure.where(kind:image):set figure(numbering:none);s("toc-graphic")}
  }
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([
        #metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<prop-art>
        #if not source-only{block(width:100%,[Insert #f.supplement #n here — #if f.kind==table{[table follows References.]}else{[caption follows References; figure supplied separately.]}])}
      ])
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<prop-art>
      #if not source-only{block(width:100%)[Unnumbered table follows References.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<prop-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{
    if not query(<prop-cell-note>).any(m=>m.value.loc==e.note.location()) and not query(<prop-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  let replay(kind,only-caps:false)=context{
    for (i,p) in query(<prop-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if kind==table and i>0{pagebreak(weak:true)}
      if kind==image and mode=="figures" and i>0 and not only-caps{pagebreak(weak:true)}
      if kind==image and not only-caps{align(center,p.body)}
      if p.n!=none{block(width:100%,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else if has(p.title){block(p.title)}

      if kind==table{
        counter("prop-note").update(0)
        context {
          {show footnote:f=>{
            counter("prop-note").step()
            context {let n=counter("prop-note").get().first();let mark=("†","‡","§","¶").at(calc.rem(n - 1,4))*(calc.floor((n - 1)/4)+1);[#super(mark)#metadata((id:i,mark:mark,loc:f.location(),body:f.body))<prop-cell-note>]}
          };p.body}
          if p.note!=none{block(p.note)}
          for item in query(<prop-cell-note>).filter(m=>m.value.id==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let refs()={
    if has(s("bibliography")){field([References],render-bib(s("bibliography"),size:10pt,leading:lead,entry-spacing:lead))}
    else if has(s("bib_manual")){field([References],s("bib_manual"))}
  }
  let appendix()={
    if has(s("appendix")){
      let d=s("appendix")
      let parts=if d.func()==[].func(){d.children}else{(d,)}
      let k=0
      counter(heading).update(0)
      set heading(numbering:(..args)=>{let n=args.pos();if n.len()==1{[Appendix #numbering("A",n.first())]}else{numbering("A.1",..n)}})
      for p in parts{
        if p.func()==heading and p.depth==1{k+=1;counter(math.equation).update(0);counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);p}
        else{let a=calc.max(k,1);set math.equation(numbering:i=>[(#numbering("A1",a,i))]);set figure(numbering:i=>numbering("A1",a,i));p}
      }
    }
    field([Supplementary material],s("supplementary"))
  }
  let body()={
    slots.body
    s("tables")
    s("figures")
  }
  if mode=="title-page"{title-page();return}
  if mode=="toc"{toc();return}
  if mode=="graphical-abstract"{show figure.where(kind:image):set figure(numbering:none);field([Abstract figure],s("graphical-abstract"));return}
  if mode=="supplement"{strong(meta.title);parbreak();appendix();refs();return}
  if mode in ("tables","figures","legends"){
    collect(body(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,only-caps:mode=="legends");if mode=="legends"{field([Figure legends],s("figure-legends"))}}
    return
  }
  title-page()
  counter(footnote).update(0)
  field([Abstract],s("abstract"))
  pair([Keywords],meta.keywords_list.join(", "))
  if has(s("graphical-abstract")){show figure.where(kind:image):set figure(numbering:none);field([Abstract Figure],s("graphical-abstract"))}
  counter(figure.where(kind:image)).update(0)
  collect(body())
  if named{field([Acknowledgments],s("acknowledgements"));field([Author contributions],s("credit"))}
  field([AI disclosure],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
  if has(s("bibliography")) or has(s("bib_manual")){refs()}
  context if query(<prop-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  context if query(<prop-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none)[Figure Legends];replay(image,only-caps:mode!="complete");s("figure-legends")
  }
  field([Supplementary file captions],s("supplementary-description"))
  if mode=="complete"{
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);appendix()}

  }else{
    if has(s("appendix")) or has(s("supplementary")){block(emph[Appendices and supplementary material are supplied separately.])}

  }
  if has(s("toc-text")) or has(s("toc-graphic")){pagebreak(weak:true);toc()}
}
