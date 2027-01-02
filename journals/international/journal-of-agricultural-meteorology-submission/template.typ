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
  let contact=(authors.filter(a=>a.at("corresponding",default:false))+authors.filter(a=>has(a.at("email",default:"")))).first(default:none)
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:3cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:"1",numbering-scope:"document",number-margin:left,number-clearance:8pt) if g("line_numbers",d:true)
  show selector(figure).or(raw,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  set math.equation(numbering:"(1)",number-align:right)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(align:left+top,inset:4pt,stroke:(x,y)=>if y==0{(top:.8pt,bottom:.5pt)}else{none})
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:8pt)
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if g("article_type",d:"full")=="short" and has(meta.title){block[Short Paper]}
    if has(meta.title){block(width:100%,sticky:true,below:15.6pt,strong(meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if authors.len()>1 and a==contact{super("*")}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in authors{
        if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){pair([Address],[#a.name: #a.address])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name: #a.present_address])}
        if has(a.at("note",default:"")){pair([Author note],[#a.name: #a.note])}
      }
      if contact!=none{
        pair([Corresponding author],contact.name)
        pair([Email],contact.at("email",default:""))
      }
      pair([Telephone],g("telephone"))
      pair([Facsimile],g("facsimile"))
      pair([Correspondence address],g("correspondence_address"))
      s("author-note")
    }
    pair([Running title],g("running_title"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:18pt)}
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
      pdf.artifact([#metadata(item)<jam-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,[#item.supplement #item.n appears on its separate page at the end of the manuscript.])}
    }
    show table:t=>{
      pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<jam-art>])
    }
    show image:i=>{
      pdf.artifact([#metadata((kind:image,n:none,supplement:[Fig.],body:i,title:none,note:none,translated:none,footnotes:[]))<jam-art>])
      if not source-only{block[Uncaptioned figure appears at the end of the manuscript.]}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<jam-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if not query(<jam-hidden-note>).any(m=>m.value==e.note.location()){e}
  let export-art(kind)=context{
    let art=query(<jam-art>).map(x=>x.value).filter(x=>x.kind==kind)
    for (i,p) in art.enumerate(){
      if i > 0{pagebreak(weak:true)}
      block(width:100%,sticky:true,[#strong(p.supplement) #p.n])
      if p.kind==table{p.body}
      else{align(center,p.body)}
    }
  }
  let captions()=context{
    let art=query(<jam-art>).map(x=>x.value)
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
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.sorted().join(", "))}
    s("body")
    if named and (has(s("acknowledgements")) or has(s("funding"))){
      heading(numbering:none)[Acknowledgments]
      s("acknowledgements")
      s("funding")
      parbreak()
    }
    field([Conflicts of interest],safe("competing-interests"))
    field([Ethics approval],safe("ethics-approval"))
    field([Data availability],safe("data-availability"))
    field([Declaration of generative AI use],safe("ai-declaration"))
    refs()
    appendix()
    s("tables")
    s("figures")
  }
  let art-content()={s("body");appendix();s("tables");s("figures")}
  let support()={
    field([Supplementary material],s("supplementary"))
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
  capture(main-content())
  context{
    if query(<jam-art>).any(x=>x.value.kind==table){pagebreak(weak:true);export-art(table)}
    if query(<jam-art>).any(x=>x.value.kind==image){pagebreak(weak:true);export-art(image)}
    if query(<jam-art>).len()>0 or has(s("figure-legends")) or has(s("table-legends")){pagebreak(weak:true);captions()}
  }
  if mode=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);support()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else{
    if has(s("supplementary")){block[Supplementary material is supplied separately.]}
    if named and has(s("cover-letter")){block[Cover letter is supplied separately.]}
  }
}
