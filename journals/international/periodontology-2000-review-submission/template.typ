#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_mode")
  let revision=mode=="revision-main"
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  set figure(gap:6pt)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:(x,y)=>if y==0 or x>0{center+top}else{left+top},inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(separator:none) if mode in ("tables","figures","legends")
  show footnote.entry:e=>context if not query(<perio-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures","tables","legends") or not query(<perio-source-note>).any(m=>m.value==e.note.location())){e}
  let table-notes(body,id,note:none)={
    counter("perio-note").update(0)
    context{
      {show footnote:f=>{
        counter("perio-note").step()
        context{
          let mark=numbering("a",counter("perio-note").get().first())
          [#super(mark)#metadata((id:id,loc:f.location(),mark:mark,body:f.body))<perio-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<perio-note>).filter(m=>m.value.id==id){block(width:100%,above:3pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;table-notes(p.body,p.number,note:p.note);p.footnotes}
    else{oni-figure-layout(p)}
  })
  let field(l,v)=if has(v){heading(numbering:none,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let conflict=if has(safe("competing-interests")){safe("competing-interests")}else if g("conflict_status")=="none"{[The authors declare no conflicts of interest.]}
  let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let title-page()={
    if has(meta.title){block(width:100%,below:lead,text(size:16pt,weight:"bold",meta.title))}
    pair([Running title],g("running_title"))
    pair([Monograph title],g("monograph_title"))
    pair([Guest Editor],g("guest_editor"))
    if named{
      let addr-author=authors.find(a=>a.name==g("present_address_author"))
      if authors.len()>0{
        authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}#if a==addr-author and has(g("present_address")){footnote(numbering:n=>"*",[Present address: #g("present_address")])}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],ca.map(a=>a.name).join(", "))
      pair([Email],if has(g("correspondence_email")){g("correspondence_email")}else{ca.at(0,default:(:)).at("email",default:"")})
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      pair([Fax],g("correspondence_fax"))
      if addr-author==none{pair([Present address],g("present_address"))}
      s("correspondence")
    }
    field([Data availability],safe("data-availability"))
    field([Funding],safe("funding"))
    field([Conflict of interest],conflict)
    field([Ethical approval],safe("ethics-statement"))
    field([Patient consent],safe("consent-statement"))
    field([Permission to reproduce material],safe("permissions"))
    field([Clinical trial registration],safe("trial-registration"))
  }
  let abstract()={
    let parts=(("abstract-objectives",[Objectives]),("abstract-methods",[Materials and Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]),("abstract-clinical-relevance",[Clinical Relevance]))
    if has(s("abstract")) or parts.any(((k,l))=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{pair(l,s(k))}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let body-part()={
    let body=if has(s("body")){s("body")}else{[]}
    let nodes=body.at("children",default:(body,))
    let idx=nodes.position(e=>e!=none and e.func()==heading and e.depth==1 and e.body in ([Methods],[Materials and Methods],[Materials and methods]))
    let active=false
    let inserted=false
    for (i,e) in nodes.enumerate(){
      if active and e!=none and e.func()==heading and e.depth==1{
        field([Use of artificial intelligence],safe("ai-disclosure"))
        active=false
        inserted=true
      }
      if e!=none{e}
      if i==idx{active=true}
    }
    if not inserted and has(safe("ai-disclosure")){
      if not active{heading(numbering:none,[Methods])}
      field([Use of artificial intelligence],safe("ai-disclosure"))
    }
    s("tables")
    s("figures")
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let capture(doc,only:false,markers:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      pdf.artifact([#metadata((kind:f.kind,n:p.number,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<perio-art>])
      if not only and markers{block(width:100%,above:4pt,below:4pt,[#p.number is supplied separately.])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:[]))<perio-art>#if not only and markers{block(above:4pt,below:4pt)[Table supplied separately.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<perio-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let collect-inline(doc)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{pdf.artifact([#metadata((kind:image,n:p.number,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<perio-art>])}
      f
    }
    doc
  }
  let replay(kind,legend:false)=context{
    for (i,p) in query(<perio-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legend{pagebreak(weak:true)}
      if kind==image and not legend{align(center,p.body)}
      if p.n!=none or has(p.title){block(width:100%,above:6pt,below:6pt,[#if p.n!=none{strong(p.n);[ ]}#p.title])}
      if has(p.translated){block(p.translated)}
      if kind==table and not legend{table-notes(p.body,("separate",i),note:p.note)}
      if kind!=table and has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let supplement()=if has(s("appendix")){
    heading(numbering:none,[Supporting information])
    set heading(numbering:"A.1")
    s("appendix")
  }
  if mode=="title-page"{title-page()}
  else if mode in ("figures","tables","legends"){
    capture(body-part(),only:true)
    if mode=="tables"{replay(table)}else{replay(image,legend:mode=="legends");field([Additional figure legends],s("figure-legends"))}
  }
  else if mode=="supplement"{supplement();refs()}
  else{
    title-page()
    if has(meta.title) and (has(s("body")) or has(s("abstract"))){pagebreak(weak:true)}
    counter(footnote).update(0)
    field([Acknowledgments],safe("acknowledgements"))
    abstract()
    if revision{capture(body-part())}else{collect-inline(body-part())}
    refs()
    context if query(<perio-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
      heading(numbering:none,[Figure legends]);replay(image,legend:true);s("figure-legends")
    }
    if mode=="complete"{supplement()}
    else if has(s("appendix")){block(emph[Supporting information is submitted separately.])}
  }
}
