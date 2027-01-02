#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let mode=g("document_part",d:"main")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contact=authors.filter(a=>a.at("corresponding",default:false)).first(default:authors.first(default:none))
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:6pt,spacing:8pt,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:12pt,below:8pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:(x:none,y:.5pt))
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:12pt,[#strong(meta.title)#if has(g("running_title")){footnote([Running title: #g("running_title")])}])}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if authors.len()>1 and a==contact{super("*")}#if has(a.at("present_address",default:"")) or has(a.at("note",default:"")){footnote([#a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name: #a.address])}
      }
      s("author-note")
      if contact!=none{block[Correspondence#footnote([#contact.name#if has(contact.at("email",default:"")){[, #contact.email]}#if has(g("correspondence_address")){[, #g("correspondence_address")]}])]}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:6pt,entry-spacing:8pt,hanging-indent:18pt)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[*Appendix #numbering("A",counter(heading).at(h.location()).first()).* #h.body])
    let a=s("appendix")
    if not a.at("children",default:(a,)).any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(kind:f.kind,n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:[])}
      else{(kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<aism-art>])
      if not source-only and f.kind==table and item.n!=none{block(width:100%,above:6pt,below:6pt,[Insert Table #item.n here])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<aism-art>])
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:[]))<aism-art>])
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<aism-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let table-body(body)=context{
    let start=here()
    counter("aism-table-note").update(0)
    {
      show footnote:f=>{
        counter("aism-table-note").step()
        context{
          let mark=numbering("a",counter("aism-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<aism-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<aism-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show footnote.entry:e=>context if not query(<aism-hidden-note>).any(m=>m.value==e.note.location()) and not query(<aism-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let export-art(kind)=context{
    let art=query(<aism-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in art.enumerate(){
      if i > 0{pagebreak(weak:true)}
      let caption=if has(p.title) or p.n!=none{[#strong(p.supplement) #p.n. #p.title]}
      if p.kind==table{if caption!=none{block(width:100%,sticky:true,caption)};table-body(p.body)}
      else{align(center,p.body);if caption!=none{block(width:100%,caption)}}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let captions()=context{
    let art=query(<aism-art>).map(x=>x.value)
    if art.len()>0 or has(s("figure-legends")) or has(s("table-legends")){
      heading(numbering:none)[Figure and table captions]
      for p in art{
        if has(p.title) or p.n!=none{block(width:100%,[#p.supplement #p.n. #p.title])}
        if has(p.translated){block(p.translated)}
        if has(p.note){block(p.note)}
        p.footnotes
      }
      s("figure-legends")
      s("table-legends")
    }
  }
  let main-content()={
    field([Abstract],s("abstract"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    s("body")
    appendix()
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      s("funding")
      parbreak()
    }
    if not named{field([Funding],s("funding-blind"))}
    field([Author contributions],safe("author-contributions"))
    field([Conflicts of interest],safe("competing-interests"))
    field([Ethics approval],safe("ethics-approval"))
    field([Data availability],safe("data-availability"))
    field([Declaration of generative AI use],safe("ai-declaration"))
    refs()
    s("tables")
    s("figures")
  }
  let art-content()={s("body");appendix();s("tables");s("figures")}
  let support()={
    field([Supplementary material],s("supplementary"))
    field([Supplementary captions],s("supplementary-caption"))
  }
  if mode=="title"{title();return}
  if mode=="cover"{title();if named{field([Cover letter],s("cover-letter"))};return}
  if mode=="supplement"{title();support();refs();return}
  if mode in ("figures","tables","captions"){
    set footnote.entry(separator:none)
    capture(art-content(),source-only:true)
    if mode=="captions"{captions()}else{export-art(if mode=="tables"{table}else{image})}
    return
  }
  title()
  if has(s("abstract")) or has(s("body")){pagebreak(weak:true)}
  capture(main-content())
  context{
    if query(<aism-art>).any(x=>x.value.kind==table){pagebreak(weak:true);export-art(table)}
    if query(<aism-art>).any(x=>x.value.kind==image){pagebreak(weak:true);export-art(image)}
    if has(s("figure-legends")) or has(s("table-legends")){pagebreak(weak:true);field([Additional figure and table captions],[#s("figure-legends")#s("table-legends")])}
  }
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supplementary-caption")){pagebreak(weak:true);support()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")) or has(s("supplementary-caption")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
