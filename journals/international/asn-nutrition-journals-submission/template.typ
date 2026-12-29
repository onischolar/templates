#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k)=meta.at(k,default:"")
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=meta.at("document_mode",default:"review-copy")
  let main=mode=="manuscript"
  let lead=15.6pt
  let safe(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt,hyphenate:false)
  set par(leading:lead,spacing:18pt,justify:false,first-line-indent:0pt)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:22pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4):set text(weight:"regular")
  show heading.where(level:5):set text(weight:"regular",style:"italic")
  show heading.where(level:6):set text(weight:"regular")
  set figure(gap:6pt,numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  show figure.caption.where(position:top):set block(sticky:true,below:5pt)
  set table(align:left+top,inset:(x:4pt,y:7.8pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  set footnote.entry(gap:lead)
  set footnote.entry(separator:none) if mode in ("figures-file","legends-file")
  show footnote.entry:e=>context if not query(<asn-note>).any(m=>m.value.loc==e.note.location()) and (mode not in ("figures-file","legends-file") or not query(<asn-source-note>).any(m=>m.value==e.note.location())){e}
  let table-notes(body,id,note:none)={
    counter("asn-note").update(0)
    context{
      {show footnote:f=>{
        counter("asn-note").step()
        context{
          let mark=str(counter("asn-note").get().first())
          [#super(mark)#metadata((id:id,loc:f.location(),mark:mark,body:f.body))<asn-note>]
        }
      };body}
      if note!=none{block(note)}
      context for item in query(<asn-note>).filter(m=>m.value.id==id){block(width:100%,above:15.6pt,[#super(item.value.mark) #item.value.body])}
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{p.words;p.captions;table-notes(p.body,p.number,note:p.note);p.footnotes}
    else{oni-figure-layout(p)}
  })
  let field(label,v)=if has(v){heading(numbering:none,label);v;parbreak()}
  let pair(label,v)=if has(v){[*#label:* #v];parbreak()}
  let part(k,label)=if has(s(k)){
    let body=s(k)
    let nodes=body.fields().at("children",default:(body,))
    if not nodes.any(el=>el.func()==heading and el.fields().at("depth",default:0)==1){heading(numbering:none,label)}
    body
    parbreak()
  }
  let affiliation(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let orgs=authors.map(affiliation).flatten().dedup()
  let title-page()={
    if has(meta.title){block(below:12pt,text(size:14pt,weight:"bold",meta.title))}
    if named{
      let degrees=str(g("author_degrees")).split(";")
      if authors.len()>0{
        authors.enumerate().map(((i,a))=>[#a.name#if has(degrees.at(i,default:"")){[, #degrees.at(i)]}#if affiliation(a).len()>0{super(affiliation(a).map(u=>str(orgs.position(x=>x==u)+1)).join(","))}]).join([, ])
        parbreak()
      }
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      pair([Corresponding author],ca.map(a=>a.name).join(", "))
      pair([Email],if has(g("correspondence_email")){g("correspondence_email")}else{ca.at(0,default:(:)).at("email",default:"")})
      pair([Correspondence address],g("correspondence_address"))
      pair([Telephone],g("correspondence_phone"))
      s("correspondence")
    }
    pair([Short title],g("short_title"))
    pair([Text word count],g("word_count"))
    pair([Abstract word count],g("abstract_word_count"))
    field([Disclaimers],safe("disclaimers"))
    field([Sources of support],safe("funding"))
    field([Abbreviations],s("abbreviations"))
  }
  let abstract-part()={
    let parts=(("abstract-background",[Background]),("abstract-objective",[Objective]),("abstract-methods",[Methods]),("abstract-results",[Results]),("abstract-conclusions",[Conclusions]))
    if has(s("abstract")) or parts.any(((k,l))=>has(s(k))){
      heading(numbering:none,[Abstract])
      if has(s("abstract")){s("abstract");parbreak()}
      for (k,l) in parts{pair(l,s(k))}
    }
    field([Trial registration],s("trial-registration"))
    field([Statement of Significance],s("statement-of-significance"))
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join(", "))}
    field([Summary],s("toc-summary"))
  }
  let body-part()={
    let body=if has(s("body")){s("body")}else{[]}
    let keys=("introduction","methods","results","discussion")
    let labs=([Introduction],[Methods],[Results],[Discussion])
    let nodes=body.fields().at("children",default:(body,))
    let idx=labs.map(l=>nodes.position(e=>e.func()==heading and e.depth==1 and (e.body==l or (l==[Methods] and e.body in ([Materials and Methods],[Materials and methods])) or (l==[Results] and e.body in ([Results and Discussion],[Results and discussion])))))
    let done=()
    for (i,e) in nodes.enumerate(){
      if i in idx{
        let j=idx.position(v=>v==i)
        for k in range(j){if idx.at(k)==none and k not in done{part(keys.at(k),labs.at(k));done.push(k)}}
        e
        s(keys.at(j))
        done.push(j)
        if j==2 and e.body in ([Results and Discussion],[Results and discussion]) and idx.at(3)==none{s("discussion");done.push(3)}
      }else{e}
    }
    for j in range(keys.len()){if j not in done{part(keys.at(j),labs.at(j))}}
  }
  let capture(doc,only:false,markers:true)={
    show figure.where(kind:image).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p==none{if not only{f};return}
      pdf.artifact([#metadata((kind:f.kind,n:p.number,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<asn-art>])
      if not only and markers{block(width:100%,above:5pt,below:5pt,[#p.number #if f.kind==table{[appears after the references.]}else{[artwork supplied separately.]}])}
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,body:t,title:none,note:none,translated:none,footnotes:[]))<asn-art>#if not only and markers{block(above:5pt)[Table appears after the references.]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<asn-source-note>])}
      pdf.artifact(doc)
    }else{doc}
  }
  let capture-all(only:false)={capture(body-part(),only:only);capture({s("tables");s("figures")},only:only,markers:false)}
  let replay(kind,legends:false,art-only:false)=context{
    for (i,p) in query(<asn-art>).map(x=>x.value).filter(x=>x.kind==kind).enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if kind==image and not legends{align(center,p.body)}
      if art-only{if p.n!=none{block(strong(p.n))}}else if p.n!=none or has(p.title){block(width:100%,above:6pt,below:6pt,sticky:kind==table,[#if p.n!=none{strong(p.n);[. ]}#p.title])}
      if not art-only and has(p.translated){block(p.translated)}
      if kind==table and not legends{table-notes(p.body,("replay",i),note:p.note)}
      if not art-only and kind!=table and has(p.note){block(p.note)}
      if not art-only{p.footnotes}
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,[References])
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let supplement()=if has(s("appendix")){
    if has(meta.title){block(below:lead,strong(meta.title))}
    if named and authors.len()>0{block(below:lead,authors.first().name)}
    heading(numbering:none,[Supplementary material])
    {set heading(numbering:"A.1");s("appendix")}
  }
  let end()={
    let ai=safe("ai-disclosure")
    let no-ai=if g("ai_status")=="none"{[The author(s) declare that no generative AI or AI-assisted technologies were used in the writing of this manuscript.]}
    let a=safe("acknowledgements")
    let c=safe("author-contributions")
    if has(a) or has(c) or has(ai) or has(no-ai){
      heading(numbering:none,[Acknowledgments]);a;parbreak()
      field([Author contributions],c)
      field([Use of generative AI],if has(ai){ai}else{no-ai})
    }
    field([Competing interests],safe("competing-interests"))
    field([Data sharing],safe("data-availability"))
  }
  if mode=="figures-file" or mode=="legends-file"{
    capture-all(only:true)
    replay(image,legends:mode=="legends-file",art-only:mode=="figures-file")
    if mode=="legends-file"{field([Additional figure legends],s("figure-legends"))}
  }else if mode=="supplement"{supplement();if has(s("appendix")){refs()}}
  else{
    title-page()
    if has(meta.title) and ("body","abstract","abstract-background","introduction").any(k=>has(s(k))){pagebreak(weak:true)}
    {
      set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if main and meta.at("line_numbers",default:true)
      show ref:r=>context if main and r.element!=none and r.element.func()==figure and r.element.kind in (image,table){
        let c=counter("asn-first-"+repr(r.target))
        c.step()
        context if c.get().first()==1{strong(r)}else{r}
      }else{r}
      abstract-part()
      capture-all()
      end()
    }
    set footnote.entry(separator:none,clearance:0pt,gap:0pt)
    if has(s("bibliography")) or has(s("bib_manual")){pagebreak(weak:true);refs()}
    if main{
      context if query(<asn-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<asn-art>).any(x=>x.value.kind==image) or has(s("figure-legends")){
        pagebreak(weak:true);heading(numbering:none,[Figure legends]);replay(image,legends:true);s("figure-legends")
      }
      if has(s("appendix")){block(emph[Supplementary material is submitted separately.])}
    }else{
      context if query(<asn-art>).any(x=>x.value.kind==table){pagebreak(weak:true);replay(table)}
      context if query(<asn-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none,[Figures]);replay(image)}
      part("figure-legends",[Additional figure legends])
      if has(s("appendix")){pagebreak(weak:true);supplement()}
    }
  }
}
