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
  let article=g("article_type",d:"article")
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let contacts=authors.filter(a=>a.at("corresponding",default:false))
  if contacts.len()==0{
    let fallback=authors.filter(a=>has(a.at("email",default:"")))
    contacts=fallback.slice(0,calc.min(1,fallback.len()))
  }
  let contacts=contacts.slice(0,calc.min(2,contacts.len()))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,justify:false,first-line-indent:0pt)
  set par.line(numbering:"1",numbering-scope:"document") if part in ("main","revision","complete","supplement")
  show selector(figure).or(table,footnote.entry):set par.line(numbering:none)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading:set block(above:15.6pt,below:10pt,sticky:true)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,justify:false)
  set table(inset:4pt,align:left+top,stroke:(x:none,y:.5pt),fill:none)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set math.equation(numbering:"(1)",number-align:right)
  let section(l,v,required:false)=if required or has(v){heading(numbering:none,outlined:false,l);if has(v){v;parbreak()}}
  let author-name(a)=if has(a.at("name_en",default:"")) and a.name_en!=a.name{[#a.name_en (#a.name)]}else{a.name}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,below:15.6pt,text(size:16pt,weight:"bold",meta.title))}
    if named and authors.len()>0{
      block(width:100%,authors.map(a=>[
        #author-name(a)#if units(a).len()>0{super(units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(","))}#if contacts.contains(a){super("*")}#if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}#if has(a.at("note",default:"")){footnote(a.note)}
      ]).join(", "))
      for (i,u) in orgs.enumerate(){block(width:100%,[#super(str(i+1)) #u])}
      for a in contacts{block(width:100%,[Correspondence: #author-name(a) #a.at("email",default:"")])}
      for a in authors{
        let details=(if has(a.at("address",default:"")) and not units(a).any(u=>u==a.address){a.at("address")},if has(a.at("email",default:"")) and not contacts.contains(a){a.email},if has(a.at("orcid",default:"")){[ORCID: #a.orcid]}).filter(has)
        if details.len()>0{block(width:100%,[#a.name: #details.join([; ])])}
      }
      s("author-note")
      s("shared-authorship")
    }
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:6pt)}
    else{s("bib_manual")}
  }
  let image-alts(c)=if c==none{()}else if c.func()==image{(c.at("alt",default:none),)}else{c.at("children",default:()).map(image-alts).flatten()+image-alts(c.at("body",default:none))}
  let meaningful-alt(body,title)=image-alts(body).filter(x=>has(x) and (title==none or x!=number-text(title))).dedup()
  let alt-line(vals)=block(width:100%,above:4pt,[*Alt text:* #if vals.len()>0{vals.join("; ")}else{[Please add a description of this figure for readers who cannot see it.]}])
  let table-body(body)=context{
    let start=here()
    counter("hgg-local-note").update(0)
    {
      show strong:it=>it.body
      show footnote:f=>{
        counter("hgg-local-note").step()
        context{
          let mark=numbering("a",counter("hgg-local-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<hgg-table-note>]
        }
      }
      body
    }
    context for m in query(selector(<hgg-table-note>).after(start).before(here())){
      block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
    }
  }
  show:oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions
      table-body(p.body)
      if p.note!=none{block(above:4pt,p.note)}
      p.footnotes
    }else{
      oni-figure-layout((..p,note:none,footnotes:none))
      alt-line(meaningful-alt(p.body,p.title))
      if p.note!=none{block(above:4pt,p.note)}
      p.footnotes
    }
  })
  let capture-figure(f)=context{
    let p=oni-parts(f)
    let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
    let d=if p==none{(body:f.body,title:if f.caption==none{none}else{f.caption.body},translated:none,note:none,footnotes:[])}else{(body:p.body,title:p.title,translated:p.translated,note:p.note,footnotes:p.footnotes)}
    pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,..d))<hgg-art>])
  }
  let capture-table(t)=pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,translated:none,note:none,footnotes:[]))<hgg-art>])
  let capture-image(i)=pdf.artifact([#metadata((kind:image,n:none,supplement:[Figure],body:i,title:none,translated:none,note:none,footnotes:[]))<hgg-art>])
  let art-content()={
    {
      show heading:h=>if article=="report"{block(width:100%,h.body)}else{h}
      s("body")
      for (k,l) in (("introduction","Introduction"),("methods","Methods"),("results","Results"),("discussion","Discussion")){
        if has(s(k)){if article!="report"{heading(numbering:none,l)};s(k);parbreak()}
      }
    }
    s("figures")
    s("tables")
    if has(s("appendix")){
      heading(numbering:none)[Appendix]
      s("appendix")
    }
  }
  let capture(content,source-only:false,images:false)={
    show figure.where(kind:table):capture-figure
    show table:capture-table
    show figure.where(kind:image):f=>if images or source-only{capture-figure(f)}else{f}
    show image:i=>if images or source-only{capture-image(i)}else{i}
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<hgg-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context{
    if not query(<hgg-hidden-note>).any(m=>m.value==e.note.location()) and not query(<hgg-table-note>).any(m=>m.value.loc==e.note.location()){e}
  }
  let output-art(kind,legends:false,original:false)=context{
    let items=query(<hgg-art>).map(m=>m.value).filter(p=>p.kind==kind)
    if legends and items.len()>0{heading(numbering:none)[Figure legends]}
    if kind==table and items.len()>0{heading(numbering:none)[Tables]}
    for (i,p) in items.enumerate(){
      if original and i > 0{pagebreak(weak:true)}
      let cap=if p.n!=none or has(p.title){[#strong[#p.supplement #p.n.] #p.title]}
      if kind==table{
        if has(cap){block(width:100%,sticky:true,cap)}
        v(6pt,weak:true)
        table-body(p.body)
      }else if not legends{align(center,p.body)}
      if legends{
        if has(cap){block(width:100%,cap)}
        alt-line(meaningful-alt(p.body,p.title))
      }
      if not original{
        if has(p.translated){block(p.translated)}
        if has(p.note){block(p.note)}
        p.footnotes
      }
    }
  }
  let supplement()={
    set figure(numbering:"S1")
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    section([Supplementary notes],s("supplementary-notes"))
    section([Supplementary material],s("supporting-information"))
    s("supplementary-figures")
    s("supplementary-tables")
    section([Supplementary methods],s("supplementary-methods"))
  }
  let required-declaration(k,l,none-k:"")={
    let v=safe(k)
    section(l,if has(v){v}else if none-k!="" and g(none-k,d:false){[None declared.]}else{none},required:true)
  }
  if part=="figures-file"{capture(art-content(),source-only:true,images:true);output-art(image,original:true);return}
  if part=="title-page"{title();return}
  if part=="cover-letter"{title();if named{section([Cover letter],s("cover-letter"))};return}
  if part=="response"{title();section([Response to reviewers],safe("reviewer-response"));return}
  if part=="graphical-abstract"{
    set page(width:101.6mm,height:101.6mm,margin:0pt,numbering:none)
    set image(width:101.6mm,height:101.6mm,fit:"contain")
    show figure:f=>f.body
    align(center+horizon,s("graphical-abstract"))
    return
  }
  title()
  if part=="supplement"{supplement();refs();return}
  section([Abstract],s("abstract"))
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  section([Teaser text],s("teaser"),required:true)
  capture(art-content(),images:part=="revision")
  required-declaration("competing-interests",[Conflicts of interest],none-k:"no_conflicts")
  required-declaration("funding",[Funding],none-k:"no_funding")
  required-declaration("data-availability",[Data availability])
  section([Author contributions],safe("author-contributions"))
  if named{section([Acknowledgments],s("acknowledgements"))}
  section([AI declaration],safe("ai-declaration"))
  refs()
  output-art(table)
  if part=="revision"{output-art(image,legends:true)}
  let support-keys=("supplementary-notes","supporting-information","supplementary-figures","supplementary-tables","supplementary-methods")
  if part=="complete"{
    if support-keys.any(k=>has(s(k))){pagebreak(weak:true);supplement()}
    section([Graphical abstract],s("graphical-abstract"))
    if named{section([Cover letter],s("cover-letter"))}
    section([Response to reviewers],safe("reviewer-response"))
  }else{
    if support-keys.any(k=>has(s(k))){block[Supplementary material is supplied separately.]}
    if has(s("graphical-abstract")){block[Graphical abstract is supplied separately.]}
  }
}
