#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let m(k,default:"")=meta.at(k,default:default)
  let has(x)=x not in (none,"",[],[ ],())
  let out=m("output",default:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let priv(k)=s(if named{k}else{k+"-blind"})
  set document(title:meta.title,author:authors.map(a=>a.name))
  let lead=if out=="supplement"{13pt}else{15.6pt}
  set page(paper:"a4",margin:if out=="supplement"{(x:25.4mm,y:31.7mm)}else{1in},numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",region:"GB",top-edge:1em,bottom-edge:0pt)
  set text(font:("Arial",)+latin-sans,size:10pt) if out=="supplement"
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:"1.1")
  show heading:set text(size:if out=="supplement"{10pt}else{12pt},weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading:set block(above:lead+4pt,below:lead,sticky:true)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  show table:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  show selector(figure).or(raw,footnote.entry):set par.line(numbering:none)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document") if m("line_numbers",default:true) and out in ("main","supplement")
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){[*#l:* #v];parbreak()}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,strong(meta.title))}
    if named{
      let chosen=authors.filter(a=>a.at("corresponding",default:false))
      let fallback=authors.find(a=>has(a.at("email",default:"")))
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        if has(a.at("present_address",default:"")){footnote([Present address: #a.present_address])}
        let us=units(a).map(u=>numbering("a",orgs.position(x=>x==u)+1))
        if us.len()>0{super(us.join(","))}
        if a.at("corresponding",default:false) or chosen.len()==0 and a==fallback{super("*")}
      }
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(numbering("a",i+1)) #u];parbreak()}
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let fallback=authors.find(a=>has(a.at("email",default:"")));if fallback!=none{corr=(fallback,)}}
      for a in corr{
        pair([Corresponding author],a.name)
        pair([Email],a.at("email",default:""))
      }
      pair([Postal address],m("correspondence_address"))
      for a in authors{if has(a.at("orcid",default:"")){pair([ORCID],[#a.name: #a.orcid])};if a not in corr and has(a.at("email",default:"")){pair([Email],[#a.name: #a.email])}}
      pair([Present address],m("present_address"))
    }
  }
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()) and not query(<export-hidden-note>).any(m=>m.value==f.note.location()){f}}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let n=counter("export-table-note").get().first()
          let mark=if n<=4{("†","‡","§","¶").at(n - 1)}else{numbering("a",n - 4)}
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
  let separate-art(kind, legends:false)=context {
    let items=query(<export-art>).map(m=>m.value).filter(x=>x.kind==kind)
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
  let capture(content,only:false)={
    show selector(figure.where(kind:image)).or(figure.where(kind:table)):f=>context{
      let p=oni-parts(f)
      if p!=none{
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes))<export-art>])
        if not only{
          if f.kind==image and out=="complete"{oni-figure-layout(p)}
          else{block(width:100%,above:6pt,below:6pt,[#f.supplement #n supplied #if f.kind==table{[at the end of the manuscript]}else{[separately]}.])}
        }
      }
    }
    show table:t=>pdf.artifact([#metadata((kind:table,n:none,supplement:[Table],body:t,title:none,note:none,translated:none,footnotes:[]))<export-art> #if not only{[Table supplied #[at the end of the manuscript].]}])
    if only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<export-hidden-note>])}
      pdf.artifact(content)
    }else{content}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if out=="supplement"{10pt}else{12pt},leading:lead,entry-spacing:lead)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    s("appendix")
  }
  let core()={s("body");s("tables");s("figures");appendix()}
  let main-content()={
    let doc=s("body")
    if has(priv("ai-declaration")){
      let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
      let i=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","material and methods","methodology"))
      if i==none{doc;heading[Methods];pair([AI disclosure],priv("ai-declaration"))}
      else{
        let n=nodes.slice(i+1).position(e=>e.func()==heading and e.depth==1)
        let end=if n==none{nodes.len()}else{i+1+n}
        nodes.slice(0,end).join();pair([AI disclosure],priv("ai-declaration"));nodes.slice(end).join()
      }
    }else{doc}
    s("tables");s("figures")
  }
  let decls()={
    let ds=(([Funding Information],"funding"),([Acknowledgements],"acknowledgements"),([Conflict of Interests],"competing-interests"),([Data Integrity Statement],"data-integrity"),([Ethical Animal Research],"ethics"),([Informed consent],"consent"),([Open Research],"data-availability"))
    if named or ds.any(x=>x.last()!="acknowledgements" and has(priv(x.last()))) or has(priv("author-contributions")){heading(numbering:none)[Declarations]}
    for (l,k) in ds{
      let v=if k=="acknowledgements"{if named{s(k)}else{none}}else{priv(k)}
      if named or has(v){heading(numbering:none,level:2,l)
        if k=="competing-interests" and named and not has(v) and m("no_conflict",default:false){[The authors have declared no conflicting interests.]}else{v}
        parbreak()
      }
    }
    field([Author contributions],priv("author-contributions"),level:2)
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let abs()={
    let kind=m("article_type",default:"original")
    let parts=(([Background],s("abstract-background")),([Objectives],s("abstract-objectives")),([Study design],s("abstract-design")),([Methods],s("abstract-methods")),([Results],s("abstract-results")),([Main limitations],s("abstract-limitations")),([Conclusions],s("abstract-conclusions")))
    if has(s("abstract")) or parts.any(x=>has(x.last())){
      heading(numbering:none,if kind=="review"{[Abstract]}else{[Summary]})
      s("abstract");parbreak()
      for (l,v) in parts{if has(v){if kind in ("review","correspondence"){v;parbreak()}else{pair(l,v)}}}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    appendix()
    field([Supplementary Items],s("supplement"))
  }
  if out=="title"{title();decls()}
  else if out=="cover"{if named{title();field([Cover letter],s("cover-letter"))}}
  else if out in ("figures","legends","tables"){capture(main-content(),only:true);separate-art(if out=="tables"{table}else{image},legends:out=="legends");if out=="legends"{s("figure-legends")}}
  else if out=="supplement"{if has(meta.title){block(strong(meta.title))};supplement();refs()}
  else{
    if out=="complete"{title();decls();pagebreak(weak:true)}
    if out=="main"{title()}else{if has(meta.title){block(strong(meta.title))}}
    abs()
    capture(main-content())
    if out=="main" and named and ("funding","acknowledgements","competing-interests","data-integrity","ethics","consent","data-availability","author-contributions").any(k=>has(s(k))){[Declarations are supplied on the separate title page.];parbreak()}
    if out=="main" and named and has(s("cover-letter")){[Cover letter is supplied separately.];parbreak()}
    context if query(<export-art>).any(x=>x.value.kind==table){pagebreak(weak:true);separate-art(table)}
    context if has(s("figure-legends")) or query(<export-art>).any(x=>x.value.kind==image){pagebreak(weak:true);heading(numbering:none)[Figure legends];separate-art(image,legends:true);s("figure-legends")}
    if has(s("supplementary-description")) or has(s("appendix")) or has(s("supplement")){
      heading(numbering:none)[List of legends for Supplementary items]
      s("supplementary-description")
      if out!="complete" and (has(s("appendix")) or has(s("supplement"))){[Supplementary items are supplied separately.];parbreak()}
    }
    refs()
    if out=="complete"{supplement();if named{field([Cover letter],s("cover-letter"))}}
  }
}
