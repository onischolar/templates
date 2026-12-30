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
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:18pt,below:lead,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  set figure(gap:lead)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show table:set text(size:12pt)
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(title,c)=if has(c){heading(numbering:none,title);c;parbreak()}
  let pair(title,c)=if has(c){[*#title:* #c];parbreak()}
  let units(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(x=>x!="").dedup()
  let all-units=authors.map(units).flatten().dedup()
  let title-page()={
    block(sticky:true,strong(meta.title))
    pair([Running head],g("running_head"))
    if named{
      for a in authors{
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(all-units.position(z=>z==u)+1)).join(","))}]
        if a.at("corresponding",default:false){super("*")}
        if has(a.at("orcid",default:"")){[ — ORCID: #a.orcid]}
        parbreak()
        for (k,label) in (("address",[Postal address]),("present_address",[Present address]),("note",[Author note])){
          if has(a.at(k,default:"")) and a.at(k) not in units(a){pair(label,a.at(k))}
        }
      }
      for (i,u) in all-units.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let cor=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],cor.map(a=>a.name).join(", "))
      pair([Email],cor.filter(a=>has(a.at("email",default:""))).map(a=>link("mailto:"+a.email,a.email)).join("; "))
      pair([Mailing address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      for k in ("title-note","author-note","present-address"){if has(s(k)){s(k);parbreak()}}
    }
    heading(numbering:none)[Conflict of Interest]
    let v=if named{s("competing-interests")}else{s("competing-interests-blind")}
    if has(v){v}
  }
  let alt-plain(c)=if c==none{""}else if c.has("text"){c.text}else if c.func() in ([ ].func(),linebreak,parbreak){" "}else if c.has("children"){c.children.map(alt-plain).join("")}else if c.has("body"){alt-plain(c.body)}else{""}
  let alt-values(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(alt-values).flatten()+alt-values(c.at("body",default:none))}
  let alt-line(body,title)=block(width:100%,above:4pt,[*Alt text:* #let a=alt-values(body).filter(v=>v not in (none,"") and v!=alt-plain(title)).dedup(); #if a.len()>0{a.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])
  let collect(doc,source-only:false)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{return f}
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      pdf.artifact([
        #metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes))<mam-art>
        #if not source-only{block(width:100%,[Insert #f.supplement #n here — #if f.kind==table{[table follows References.]}else{[caption follows References; figure supplied separately.]}])}
      ])
    }
    show table:t=>pdf.artifact([
      #metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:none))<mam-art>
      #if not source-only{block(width:100%)[Unnumbered table follows References.]}
    ])
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<mam-hidden-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  show footnote.entry:e=>context{
    if not query(<mam-cell-note>).any(m=>m.value.loc==e.note.location()) and not query(<mam-hidden-note>).any(m=>m.value==e.note.location()){e}
  }
  let replay(kind,only-caps:false)=context{
    for (i,p) in query(<mam-art>).map(m=>m.value).filter(x=>x.kind==kind).enumerate(){
      if kind==table and i>0{pagebreak(weak:true)}
      if kind==image and mode=="figures" and i>0 and not only-caps{pagebreak(weak:true)}
      if kind==image and not only-caps{align(center,p.body)}
      if p.n!=none{block(width:100%,sticky:kind==table,[*#p.supplement #p.n.* #p.title])}else if has(p.title){block(p.title)}
      if kind==image{alt-line(p.body,p.title)}
      if kind==table{
        counter("mam-note").update(0)
        context {
          {show footnote:f=>{
            counter("mam-note").step()
            context {let mark=numbering("a",counter("mam-note").get().first());[#super(mark)#metadata((id:i,mark:mark,loc:f.location(),body:f.body))<mam-cell-note>]}
          };p.body}
          if p.note!=none{block(p.note)}
          for item in query(<mam-cell-note>).filter(m=>m.value.id==i){block(width:100%,above:4pt,[#super(item.value.mark) #item.value.body])}
        }
      }
      if p.translated!=none{block(p.translated)}
      if kind!=table and p.note!=none{block(p.note)}
      p.footnotes
    }
  }
  let refs()={
    if has(s("bibliography")){field([References],render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead))}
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
  if mode=="graphical-abstract"{field([Graphical Abstract],s("graphical-abstract"));return}
  if mode=="supplement"{strong(meta.title);parbreak();appendix();refs();return}
  if mode in ("tables","figures","legends"){
    collect(body(),source-only:true)
    if mode=="tables"{replay(table)}
    else{replay(image,only-caps:mode=="legends");if mode=="legends"{field([Figure legends],s("figure-legends"))}}
    return
  }
  title-page()
  pagebreak(weak:true)
  field([Abstract],s("abstract"))
  pair([Keywords],meta.keywords_list.join(", "))
  if has(s("abstract")){pagebreak(weak:true)}
  collect(body())
  if named{field([Acknowledgments],s("acknowledgements"));field([Funding],s("funding"));field([Author contributions],s("credit"))}
  field([Data availability],s(if named{"data-availability"}else{"data-availability-blind"}))
  field([AI disclosure],s(if named{"ai-declaration"}else{"ai-declaration-blind"}))
  if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
  context if query(<mam-art>).any(m=>m.value.kind==table){pagebreak(weak:true);replay(table)}
  context if query(<mam-art>).any(m=>m.value.kind==image) or has(s("figure-legends")){
    pagebreak(weak:true);heading(numbering:none)[Figure Legends];replay(image,only-caps:mode!="complete");s("figure-legends")
  }
  if mode=="complete"{
    if has(s("appendix")) or has(s("supplementary")){pagebreak(weak:true);appendix()}
    if has(s("graphical-abstract")){pagebreak(weak:true);field([Graphical Abstract],s("graphical-abstract"))}
  }else{
    if has(s("appendix")) or has(s("supplementary")){block(emph[Appendices and supplementary material are supplied separately.])}
    if has(s("graphical-abstract")){block(emph[Graphical abstract is supplied separately.])}
  }
}
