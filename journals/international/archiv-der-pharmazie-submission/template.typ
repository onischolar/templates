#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,default:"")=meta.at(k,default:default)
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let priv(k)=s(if named{k}else{k+"-blind"})
  let authors=if named{meta.authors}else{()}
  let units(a)=a.affiliation_list.map(u=>u.name).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let out=m("output_part",default:"manuscript")
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:bottom+center)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:8.7pt+6pt,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set block(above:16pt,below:8pt,sticky:true)
  show heading:set text(size:14pt,weight:"bold")
  show heading.where(level:2):set text(size:12pt)
  show heading.where(level:3):set text(size:12pt,style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(size:11pt)
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  set table(align:left+top)
  show footnote.entry:f=>context if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}
  let table-body(body)=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a)",counter("export-table-note").get().first())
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
  let field(l,x)=if has(x){heading(numbering:none,l);x;parbreak()}
  let pair(l,x)=if has(x){[*#l:* #x];parbreak()}
  let front()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    let kind=m("article_type",default:"Research Article")
    if kind!="Research Article"{block(emph(kind))}
    if named{
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      if corr.len()==0{let a=authors.find(a=>has(a.at("email",default:"")));if a!=none{corr=(a,)}}
      for (i,a) in authors.enumerate(){
        if i>0{[, ]}
        a.name
        let ids=units(a).map(u=>str(orgs.position(x=>x==u)+1))
        if ids.len()>0{super(ids.join(","))}
        if a in corr{super("*")}
      }
      parbreak()
      for (i,u) in orgs.enumerate(){[#super(str(i+1)) #u];parbreak()}
      for a in corr{pair([Correspondence],a.name);pair([E-mail],a.at("email",default:""))}
      pair([Postal address],m("correspondence_address"))
      if has(s("author-addresses")){s("author-addresses");parbreak()}
    }
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
    field([Abstract],s("abstract"))
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:5pt)}else{s("bib_manual")}
  }
  let toc()=if has(s("toc-text")) or has(s("toc-graphic")){
    heading[Table of contents]
    s("toc-text")
    if has(s("toc-graphic")){show figure:f=>f.body;block(width:100%,align(center,s("toc-graphic")))}
  }
  let supplementary()=if has(s("supporting-information")){
    heading[Supporting Information]
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    s("supporting-information")
  }
  if out=="toc"{toc()}
  else if out=="supporting"{if has(meta.title){block(strong(meta.title))};supplementary();refs()}
  else{
    front()
    s("body")
    s("tables");s("figures");field([Additional figure legends],s("figure-legends"))
    field([Experimental],s("experimental-methods"))
    field([Statistical analysis],s("statistical-analysis"))
    field([Ethics statement],priv("ethics-statement"))
    if (named and has(s("acknowledgements"))) or has(priv("funding")) or has(priv("author-contributions")) or has(priv("ai-declaration")){
      heading[Acknowledgments]
      if named{s("acknowledgements")}
      pair([Funding],priv("funding"))
      pair([Author contributions],priv("author-contributions"))
      pair([AI disclosure],priv("ai-declaration"))
    }
    heading[Conflict of Interest]
    if has(priv("conflict-of-interest")){priv("conflict-of-interest")}else if named and m("no_conflict",default:false){[The authors declare no conflicts of interest.]}
    field([Data availability],priv("data-availability"))
    field([Supporting Information],s("supporting-note"))
    if out!="complete" and has(s("supporting-information")){[Supporting information is supplied as a separate file.];parbreak()}
    refs()
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      s("appendix")
    }
    if out=="complete"{supplementary()}
    if has(s("toc-text")) or has(s("toc-graphic")){pagebreak(weak:true);toc()}
  }
}
