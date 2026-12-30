#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],(),[ ])
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let lead=if g("double_spacing",d:false){15.6pt}else{4.56pt}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(first-line-indent:0pt,leading:lead,spacing:lead,justify:false)
  set heading(numbering:none)
  show heading:set text(size:14pt,weight:"bold")
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading.where(level:2):set text(size:12pt,weight:"bold")
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4):set text(size:11pt,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:image):set figure(supplement:[Figure])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set align(left)
  set figure(gap:6pt)
  show figure.caption:set text(size:11pt)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show figure.caption:set align(left)
  set table(stroke:(_,y)=>if y==0{(top:.8pt,bottom:.5pt)},inset:(x:4pt,y:4pt),align:left+top)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set footnote.entry(separator:none)
  show footnote.entry:none
  show footnote:f=>context{
    let mark=numbering("a",counter("jce-ref-note").get().first()+1)
    counter("jce-ref-note").step()
    [#super([Note #mark])#metadata((mark:mark,body:f.body))<jce-ref-note>]
  }
  show figure.where(kind:table):f=>context{
    let start=here()
    counter("jce-table-note").update(0)
    {
      show footnote:n=>{
        counter("jce-table-note").step()
        context{
          let mark=numbering("a",counter("jce-table-note").get().first())
          [#super(mark)#metadata((mark:mark,body:n.body))<jce-table-note>]
        }
      }
      f
    }
    context for x in query(selector(<jce-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(x.value.mark) #x.value.body])
    }
  }
  let sec(k,t)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:12pt,sticky:true,text(size:17pt,weight:"bold",meta.title))}
  let people()=if named{
    if authors.len()>0{
      block(authors.map(a=>[#a.name#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if a.at("corresponding",default:false){super("*")}]).join(", "))
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      for a in authors.filter(a=>a.at("corresponding",default:false)){
        if has(a.at("email",default:"")){block([*Correspondence:* #a.name, #a.email])}
      }
    }
  }
  let author-notes()=if named{
    let any=authors.any(a=>("orcid","address","present_address","note").any(k=>has(a.at(k,default:""))) or (not a.at("corresponding",default:false) and has(a.at("email",default:""))))
    if any or has(s("author-note")){
      heading(numbering:none)[Author information]
      for a in authors{
        for (k,l) in (("orcid","ORCID"),("present_address","Present address"),("address","Address"),("note","Author note")){
          if has(a.at(k,default:"")){block([#a.name — #l: #a.at(k)])}
        }
        if not a.at("corresponding",default:false) and has(a.at("email",default:"")){block([#a.name: #a.email])}
      }
      s("author-note")
    }
  }
  let front()={
    if has(g("article_type")){block(text(weight:"bold",g("article_type")))}
    title();people()
    if has(s("abstract")){
      heading(numbering:none)[Abstract]
      {
        show figure:f=>context{
          let p=oni-parts(f)
          let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
          let body=if p==none{f.body}else{p.body}
          let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
          pdf.artifact([#metadata((kind:f.kind,n:n,supp:f.supplement,body:body,cap:cap,note:if p==none{none}else{p.note},translated:if p==none{none}else{p.translated},footnotes:if p==none{none}else{p.footnotes}))<jce-abstract-art>])
          [The display element is presented with the main text.]
        }
        show table:t=>pdf.artifact([#metadata((kind:table,n:none,supp:[Table],body:t,cap:none,note:none,translated:none,footnotes:none))<jce-abstract-art>])
        s("abstract")
      }
      context if query(<jce-abstract-art>).any(x=>x.value.kind==table and x.value.cap==none){block([The table is presented with the main text.])}
      parbreak()
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let research-body()={
    let body=s("body")
    let k=if named{"ethics"}else{"ethics-blind"}
    if not has(s(k)){body;return}
    let nodes=if has(body){body.at("children",default:(body,))}else{()}
    let i=nodes.position(x=>x.func()==heading and {let t=lower(number-text(x.body));t.contains("method") or t.contains("experimental")})
    if i==none{body;sec(k,[Methods — ethics and informed consent])}
    else{
      let depth=nodes.at(i).at("depth",default:1)
      let b=range(i+1,nodes.len()).find(j=>nodes.at(j).func()==heading and nodes.at(j).at("depth",default:1)<=depth)
      let end=if b==none{nodes.len()}else{b}
      nodes.slice(0,end).join()
      block(sticky:true,strong([Ethics and informed consent]));s(k);parbreak()
      nodes.slice(end).join()
    }
  }
  let image-alt(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alt).flatten()+image-alt(c.at("body",default:none))}
  let alt-line(body,cap)={
    let alts=image-alt(body).filter(a=>has(a) and a!=number-text(cap))
    if alts.len()>0{block(width:100%,above:3pt,[*Alt text:* #alts.join("; ")])}
  }
  show figure.where(kind:image):f=>context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let body=if p==none{f.body}else{p.body}
    let cap=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
    pdf.artifact([#metadata((n:n,supp:f.supplement,body:body,cap:cap,note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jce-art>])
    if mode=="figures"{}else if f.caption==none{f;alt-line(body,cap)}else{show figure.caption:c=>[#c #alt-line(body,cap)];f}
  }
  let si=("appendix","supplementary","supporting-information","student-material","instructor-material").any(k=>has(s(k)))
  let statements()={
    author-notes()
    if has(s("supporting-description")) or has(s("supporting-note")) or si{
      heading(numbering:none)[Associated Content]
      block(sticky:true,strong([Supporting Information]));s("supporting-description");s("supporting-note");if si and mode!="preview"{block(emph([Supporting Information is supplied separately.]))};parbreak()
    }
    if named and (has(s("acknowledgements")) or has(s("funding")) or has(s("ai-declaration"))){
      heading(numbering:none)[Acknowledgments];s("acknowledgements");s("funding");s("ai-declaration");parbreak()
    }else if not named{sec("ai-declaration-blind",[AI disclosure])}
    if named{sec("author-contributions",[Author contributions])}
    sec(if named{"data-availability"}else{"data-availability-blind"},[Data availability])
    sec(if named{"competing-interests"}else{"competing-interests-blind"},[Competing interests])
  }
  let refs()=context{
    let notes=query(<jce-ref-note>)
    if has(s("bibliography")) or has(s("bib_manual")) or notes.len()>0{
      heading(numbering:none)[References]
      if has(s("bibliography")){render-bib(s("bibliography"),size:11pt,leading:lead,entry-spacing:4pt,hanging-indent:1.5em)}else{s("bib_manual")}
      for n in notes{block(width:100%,above:4pt,[*Note #n.value.mark.* #n.value.body])}
    }
  }
  let supplemental()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    heading(numbering:none)[Supporting Information]
    s("appendix");s("supplementary");s("supporting-information")
    sec("student-material",[Student materials]);sec("instructor-material",[Instructor materials])
  }
  let abstract-art()=context{
    let before-img=counter(figure.where(kind:image)).get().first()
    let before-tab=counter(figure.where(kind:table)).get().first()
    for x in query(<jce-abstract-art>).map(m=>m.value){
      if x.cap==none and x.n==none and x.kind==table{x.body}
      else{
        figure(x.body,kind:x.kind,supplement:x.supp,numbering:if x.n==none{none}else{_=>x.n},caption:if x.cap==none{none}else{x.cap})
        x.note;x.translated;x.footnotes
      }
    }
    counter(figure.where(kind:image)).update(before-img)
    counter(figure.where(kind:table)).update(before-tab)
  }
  let special(k,label)=context{
    let before=counter(figure.where(kind:image)).get().first()
    {show figure.where(kind:image):set figure(supplement:label,numbering:n=>str(n - before));s(k)}
    counter(figure.where(kind:image)).update(before)
  }
  let content()={
    front();abstract-art();research-body()
    if has(s("hazards")) or g("article_type") in ("Activity","Demonstration","Laboratory Experiment"){
      heading(numbering:none)[Hazards];if has(s("hazards")){s("hazards");parbreak()}
    }
    s("tables");s("figures")
    special("schemes",[Scheme]);special("charts",[Chart])
  }
  let graphic()={set figure(numbering:none);s("toc-graphic");s("graphical-abstract")}
  if mode=="cover-letter"{if named{title();people();s("cover-letter")};return}
  if mode=="supporting"{title();supplemental();refs();return}
  if mode=="toc-graphic"{
    set page(width:3.25in,height:1.75in,margin:0pt,numbering:none,header:none,footer:none)
    show figure:f=>f.body
    graphic();return
  }
  if mode=="figures"{
    {
      set heading(outlined:false)
      show heading:set heading(outlined:false)
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,pagebreak,quote,line,rect,table):none
      show figure.where(kind:table):none
      show footnote:none
      pdf.artifact({content();supplemental()})
    }
    context for (i,x) in query(<jce-art>).map(m=>m.value).enumerate(){
      if i>0{pagebreak(weak:true)}
      align(center,x.body)
      if has(x.cap){block([*#x.supp #x.n.* #x.cap])}
      alt-line(x.body,x.cap);x.note;x.footnotes
    }
    return
  }
  content()
  statements();refs()
  if mode=="preview"{
    if si{pagebreak(weak:true);supplemental()}
    if has(s("toc-graphic")) or has(s("graphical-abstract")){pagebreak(weak:true);graphic()}
    if named{sec("cover-letter",[Cover letter])}
  }else{
    if has(s("toc-graphic")) or has(s("graphical-abstract")){pagebreak(weak:true);heading(numbering:none)[For Table of Contents Only];graphic()}
    if named and has(s("cover-letter")){block(emph([The cover letter is supplied separately.]))}
  }
}
