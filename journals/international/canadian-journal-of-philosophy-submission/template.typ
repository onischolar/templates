#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:[])
  let has(x)=x not in (none,"",[],(),[ ])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  set document(title:if has(meta.title){meta.title}else{"Manuscript"},author:authors.map(x=>x.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:bottom+center)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:.85em,bottom-edge:-.15em,lang:"en",hyphenate:false)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:.5in,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:2):set text(style:"italic")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show figure.caption.where(position:top):set block(sticky:true)
  set table(stroke:(_,y)=>if y==0{(top:.75pt,bottom:.5pt)}else{none},inset:(x:4pt,y:4pt))
  show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
  let sec(k,label,allow:true)=if allow and has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){align(center,block(width:100%,text(weight:"bold",meta.title)))}
  let author-info()=if named{
    set par(first-line-indent:0pt)
    for x in authors{
      block(width:100%,strong(x.name))
      let units=x.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      if units.len()>0{block(units.join("; "))}
      if x.at("corresponding",default:false){block([Corresponding author#if has(x.at("email",default:"")){[: #x.email]}])}
      else if has(x.at("email",default:"")){block([Email: #x.email])}
      if has(x.at("orcid",default:"")){block([ORCID: #x.orcid])}
      if has(x.at("present_address",default:"")){block([Present address: #x.present_address])}
      if has(x.at("note",default:"")){block(x.note)}
      if has(x.at("address",default:"")) and not units.any(u=>u==x.address){block([Address: #x.address])}
    }
    if authors.any(x=>x.at("equal_contribution",default:false)){block([Equal contribution: #authors.filter(x=>x.at("equal_contribution",default:false)).map(x=>x.name).join(", ")])}
  }
  let declarations()=if named{
    sec("acknowledgements",[Acknowledgments])
    sec("funding",[Funding disclosure])
    sec("ai-declaration",[AI use disclosure]);sec("data-availability",[Data availability])
    sec("conflicts",[Conflicts of interest])
    sec("author-note",[Author note])
    if not has(s("conflicts")) and g("no_competing_interests",d:false){block([Competing interests: The author(s) declare none.])}
  }
  let source-art(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:image)).at(f.location()))}
        pdf.artifact([#metadata((n:n,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<cjp-art>])
        if not source-only{block(width:100%,above:6pt,below:6pt,[Figure #n is supplied separately.])}
      }
    }
    if source-only{
      show heading:set heading(bookmarked:false,outlined:false)
      show figure.where(kind:table):set figure(alt:"Table")
      set math.equation(alt:"Equation")
      show math.equation:e=>pdf.artifact([])
      show figure.where(kind:table):f=>pdf.artifact([])
      show selector(text).or(heading).or(ref).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect).or(table):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<cjp-hidden-note>])}
      content
    }else{content}
  }
  show footnote.entry:f=>context{if not query(<cjp-hidden-note>).any(x=>x.value==f.note.location()){f}}
  let image-alt(v)={
    if v==none{return ()}
    if v.func()==image{return (v.at("alt",default:none),)}
    let kids=v.at("children",default:())
    if v.has("body"){kids.push(v.body)}
    kids.map(image-alt).flatten()
  }
  let art(legends:false)=context{
    for (i,x) in query(<cjp-art>).map(m=>m.value).enumerate(){
      if not legends and i>0{pagebreak(weak:true)}
      if not legends{{
       let xs=image-alt(x.body).filter(v=>has(v) and v!=number-text(x.title))
       set figure(numbering:none,alt:if xs.len()>0{xs.join("; ")}else{"Figure "+if x.n==none{""}else{str(x.n)}})
       oni-figure(x.body,kind:image)
      }}
      if x.title!=none{block([Figure #x.n. #x.title])}
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      x.footnotes
    }
  }
  let method=s(if named{"ai-methods"}else{"anonymous-ai-methods"})
  let mainbody()={
    let nodes=s("body").at("children",default:(s("body"),))
    let at=if has(method){nodes.position(h=>h.func()==heading and h.at("level",default:h.at("depth",default:1))==1 and h.body in ([Method],[Methods],[Methodology],[Materials and Methods]))}
    let cut=if at==none{nodes.len()}else{range(at+1,nodes.len()).find(i=>nodes.at(i).func()==heading and nodes.at(i).at("level",default:nodes.at(i).at("depth",default:1))==1)}
    let pos=if cut==none{nodes.len()}else{cut}
    nodes.slice(0,pos).join()
    if has(method){block([*AI use in methodology:* #method])}
    nodes.slice(pos).join()
    s("tables");s("figures");sec("appendix",[Appendix])
  }
  let abs()={
    if has(s("abstract")){heading(numbering:none)[Abstract];{set par(first-line-indent:0pt);s("abstract")};parbreak()}
    if meta.keywords_list.len()>0{block([#emph[Keywords:] #meta.keywords_list.join(", ")])}
  }
  let bib()=if has(s("bibliography")) or has(s("bib_manual")){
    pagebreak(weak:true)
    heading(numbering:none)[References]
    render-bib(if has(s("bibliography")){s("bibliography")}else{s("bib_manual")},size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)
  }
  if mode=="cover"{title();author-info();block(if g("article_type",d:"article")=="discussion"{[Discussion note]}else{[Article]});sec("cover-letter",[Cover letter],allow:named);return}
  if mode=="response"{sec("reviewer-response",[Response to reviewers],allow:named);return}
  if mode=="supplement"{sec("supplementary",[Supplementary material]);return}
  if mode=="figures"{
    set footnote.entry(separator:none)
    source-art(mainbody(),source-only:true);art();sec("figure-legends",[Figure legends]);return
  }
  title()
  author-info()
  if has(g("word_count")){block([Word count: #g("word_count")])}
  abs()
  if mode=="accepted"{source-art(mainbody());art(legends:true)}else{mainbody()}
  sec("figure-legends",[Figure legends])
  if named{declarations();sec("biography",[Author biographies])}
  else{sec("anonymous-ai-declaration",[AI use disclosure]);sec("anonymous-data-availability",[Data availability])}
  bib()
  if mode=="complete"{sec("supplementary",[Supplementary material]);sec("cover-letter",[Cover letter],allow:named);sec("reviewer-response",[Response to reviewers],allow:named)}
  else{
    if has(s("supplementary")){block([Supplementary material is supplied separately.])}
    if named and has(s("cover-letter")){block([Cover letter is supplied separately.])}
    if named and has(s("reviewer-response")){block([Response to reviewers is supplied separately.])}
  }
}
