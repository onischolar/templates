#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ],())
  let part=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:2.5cm,top:2cm,bottom:2.5cm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  let lead=15.6pt
  set par(leading:lead,spacing:lead,justify:false,first-line-indent:.5in)
  set heading(numbering:"1.1")
  show heading:set text(weight:"bold",size:12pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:12pt,below:6pt,sticky:true)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(weight:"bold")
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set text(size:12pt)
  show figure.caption:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  set table(align:left+top,stroke:(x:none,y:.5pt),inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:lead,spacing:lead)
  let sec(t,k)=if has(s(k)){heading(numbering:none,t);s(k);parbreak()}
  let safe(k)=if named{k}else{k+"-blind"}
  let title()=block(width:100%,below:12pt,sticky:true,align(center,strong(meta.title)))
  let author-info()=if named{
    let units(a)=a.at("affiliation_list",default:()).filter(u=>has(u.at("name",default:"")) or has(u.at("name_en",default:"")))
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let orgs=authors.map(units).flatten().dedup(key:uname)
    let corr=authors.filter(a=>a.at("corresponding",default:false))
    if corr.len()==0{corr=authors.filter(a=>has(a.at("email",default:""))).slice(0,calc.min(1,authors.filter(a=>has(a.at("email",default:""))).len()))}
    let marks(a)=units(a).map(u=>numbering("a",orgs.position(v=>uname(v)==uname(u))+1)).join(",")
    block(width:100%,below:8pt,authors.map(a=>[#a.name#if has(marks(a)){super(marks(a))}#if a in corr{super("*")}#if has(a.at("note",default:"")) or has(a.at("present_address",default:"")){footnote([#a.at("note",default:"")#if has(a.at("present_address",default:"")){[ Present address: #a.present_address]}])}]).join(", "))
    for (i,u) in orgs.enumerate(){block(width:100%,[#super(numbering("a",i+1)) #uname(u)])}
    for a in authors {
      if has(a.at("address",default:"")){block([#a.name: #a.address])}
      if has(a.at("email",default:"")) or a in corr{block([#if a in corr{[Corresponding author: ]}#a.name#if has(a.at("email",default:"")){[, #a.email]}])}
      for (l,k) in (("Telephone","phone"),("ORCID","orcid"),("Professional title","position")){if has(a.at(k,default:"")){block([#a.name — #l: #a.at(k)])}}
    }
    if has(s("contact-details")){s("contact-details")}
    if has(s("group-authorship")){s("group-authorship")}
  }
  let declarations()={
    for (k,t) in (("author-contributions",[CRediT authorship contribution statement]),("funding",[Funding]),("conflicts",[Declaration of competing interests]),("data-availability",[Data availability statement]),("ethics",[Ethics approval]),("consent-participate",[Consent]),("consent-publication",[Consent for publication]),("permissions",[Permissions]),("trial-registration",[Trial registration])){sec(t,safe(k))}
    sec([Declaration of generative AI and AI-assisted technologies in the manuscript preparation process],safe("ai-declaration"))
    sec([Acknowledgements],safe("acknowledgements"))
  }
  let author-front()={
    author-info()
    if named{sec([Author note],"author-note");sec([Present address],"present-address");sec([Author biography],"biography")}
    else{sec([Present address note],"present-address-blind")}
  }
  let title-file()={title();author-front();if has(g("word_count")){block([Word count: #g("word_count")])}}
  let bib()=if has(s("bibliography")){heading(numbering:none)[References];render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}
  let source-art(content,appendix:false) = {
    show selector(figure.where(kind:image)).or(figure.where(kind:table)): f=>context {
      let p=oni-parts(f)
      if p!=none {
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((appendix:appendix,kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
      }
    }
    show table:t=>pdf.artifact([#metadata((appendix:appendix,kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])
    show selector(text).or(heading).or(ref).or(math.equation).or(list).or(enum).or(parbreak).or(raw).or(quote).or(line).or(rect):none
    show footnote:f=>context {pdf.artifact([#metadata(f.location())<export-hidden-note>])}
    pdf.artifact(content)
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      if p.above{p.captions;v(6pt,weak:true)}
      table-body(p.body)
      if not p.above{v(6pt,weak:true);p.captions}
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind and not x.at("appendix",default:false))
    for (i,x) in items.enumerate(){
      let caption=if x.n!=none or x.title!=none{[#x.supplement #x.n. #if x.title!=none{x.title}]}
      if not legends and i>0{pagebreak(weak:true)}
      if kind==table and caption!=none{block(width:100%,below:6pt,sticky:true,caption)}
      if not legends{if kind==table{table-body(x.body)}else{align(center,x.body)}}
      if kind!=table and caption!=none{block(width:100%,above:6pt,caption)}
      
      if x.translated!=none{block(x.translated)}
      if x.note!=none{block(x.note)}
      if not legends{x.footnotes}
    }
  }
  let render-appendix()={
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=ap.at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,starts.len())){
        let a=numbering("A",i+1)
        let start=if i==0{0}else{starts.at(i)}
        let stop=starts.at(i+1,default:pieces.len())
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set figure(numbering:n=>a+"."+str(n))
          set math.equation(numbering:n=>"("+a+"."+str(n)+")")
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{a}else{a+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:12pt,below:6pt,sticky:true,strong([Appendix #a. #if h.body!=[Appendix]{h.body}]))
          if starts.len()==0{heading(level:1,[Appendix])}
          pieces.slice(start,stop).join()
        }
      }
    }
  }
  let all-art()={source-art(s("body"));source-art(s("tables"));source-art(s("figures"));source-art(render-appendix())}
  let capture(f)=context{
    let p=oni-parts(f)
    if p==none{return f}
    let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
    if n!=none{block(width:100%,align(center,[#text("<<Insert ")#f.supplement #n#text(" here>>")]))}
    pdf.artifact([#metadata((origin:f.location(),kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
  }
  let flow(b,source:false)={
    if part=="preview"{return b}
    show figure.where(kind:image):set figure(alt:"See the separate artwork file.")
    show figure.where(kind:image):capture
    if g("table_placement",d:"inline")=="end"{
      show figure.where(kind:table):set figure(alt:"See the table at the end of the manuscript.")
      show figure.where(kind:table):capture
      show table:t=>{block([Insert Table here]);pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art>])}
      b
    }else{b}
  }
  if part=="title-page"{title-file();return}
  if part=="declaration"{title-file();sec([Declaration of competing interests],safe("conflicts"));return}
  if part=="supplement"{title();block([Ecological Frontiers — Supporting material]);author-front();s("supplement");sec([Supporting material captions],"supplementary-caption");bib();return}
  if part=="cover"{title-file();sec([Cover letter],safe("cover-letter"));return}
  if part in ("figures","tables","captions"){set page(numbering:none);all-art();if part=="captions"{heading(numbering:none)[Figure captions];separate-art(image,legends:true);sec([Additional captions],"figure-legends")}else{separate-art(if part=="tables"{table}else{image})};return}
  title-file()
  if has(s("abstract")){heading(numbering:none)[Abstract];s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block(width:100%,[#strong[Keywords:] #meta.keywords_list.join("; ")])}
  if has(g("chemical_compounds")){heading(numbering:none)[Chemical compounds studied in this article];block(g("chemical_compounds"))}
  counter(heading).update(0)
  flow({s("body");sec([Conclusion],"conclusion");s("tables");s("figures")})
  sec([Notes],"notes")
  declarations()
  if has(s("bibliography")){pagebreak(weak:true);bib()}
  if has(s("appendix")){pagebreak(weak:true);flow(render-appendix())}
  if part!="preview"{
    if g("table_placement",d:"inline")=="end"{context if query(<export-art>).any(m=>m.value.kind==table){pagebreak(weak:true);separate-art(table)}}
    context if query(<export-art>).any(m=>m.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure captions];separate-art(image,legends:true)}
  }
  sec([Additional figure captions],"figure-legends")
  if part=="preview"{sec([Supporting material],"supplement");sec([Supporting material captions],"supplementary-caption");sec([Cover letter],safe("cover-letter"))}
  else if has(s("supplement")){block([Supporting material is supplied separately.])}
}
