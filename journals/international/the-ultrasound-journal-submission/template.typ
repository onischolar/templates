#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(v)=v not in (none,"",[],[ ],())
  let g(k,default:"")=meta.at(k,default:default)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let mode=g("document_part",default:"main")
  let style-size=12pt
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:style-size,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",default:true)
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show heading:set text(size:style-size,weight:"bold")
  show heading.where(level:1):set align(left)
  show heading.where(level:2):set text(style:"normal")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(weight:"regular",style:"italic")
  show heading:set block(above:lead+6pt,below:lead,sticky:true)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(left)
  set figure.caption(separator:[ ])
  set figure(gap:6pt)
  set table(inset:(x:4pt,y:5pt),align:left+top)
  show table.cell:set par(leading:lead,spacing:0pt,first-line-indent:0pt)
  let table-body(body)=context{
    let start=here()
    counter("table-note-local").update(0)
    {
      show footnote:f=>{
        counter("table-note-local").step()
        context{let mark=numbering("a",counter("table-note-local").get().first());[#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<table-note-local>]}
      }
      body
    }
    context for m in query(selector(<table-note-local>).after(start).before(here())){block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])}
  }
  show footnote.entry:e=>context if not query(<table-note-local>).any(m=>m.value.loc==e.note.location()){e}
  show:oni-figures.with(layout:p=>{
    let captions={p.words;if p.number!=none{block(width:100%,sticky:p.above,[#strong(p.number) #p.title]);if p.translated!=none{block(p.translated)}}else{p.captions}}
    if p.above{captions;v(5pt,weak:true)}
    if p.kind==table{table-body(p.body)}else{p.body}
    if not p.above{v(5pt,weak:true);captions}
    if p.note!=none{block(p.note)}
    p.footnotes
  })
  set math.equation(numbering:"(1)")
  let part(k,label,level:1)=if has(s(k)){
    let item=s(k)
    if not item.at("children",default:(item,)).any(e=>e.func()==heading and e.depth==level){heading(level:level,numbering:none,label)}
    item;parbreak()
  }
  let safe(k)=s(if named{k}else{k+"-blind"})
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,text(size:14pt,weight:"bold",meta.title))}
  let field(label,v)=if has(v){[#strong(label) #v];parbreak()}
  let title-record()={
    title()
    if named {
      let units(a)=a.at("affiliation_list",default:()).map(u=>u.name).filter(has).dedup()
      let all=authors.map(units).flatten().dedup()
      for (i,a) in authors.enumerate(){
        [#a.name#if units(a).len()>0{super(units(a).map(u=>str(all.position(q=>q==u)+1)).join(","))}]
        parbreak()
        field([ORCID:],a.at("orcid",default:""));field([Present address:],a.at("present_address",default:""));field([Author note:],a.at("note",default:""))
      }
      for (i,u) in all.enumerate(){[#super(str(i+1)) #u];parbreak()}
      let c=authors.filter(a=>a.at("corresponding",default:false))
      if c.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));c=e.slice(0,calc.min(1,e.len()))}
      for a in c{field([Corresponding author:],a.name);field([Email:],a.at("email",default:""))}
      field([Correspondence address:],g("correspondence_address"));part("correspondence",[Contact details])
    }
  }
  let declarations()={
    let na=str(g("not_applicable_declarations")).split(regex("\\s*;\\s*"))
    let items=(("ethics-approval",[Ethics approval and consent to participate]),("consent-to-publish",[Consent for publication]),("data-availability",[Availability of data and materials]),("competing-interests",[Competing interests]),("funding",[Funding]),("author-contributions",[Authors' contributions]),("acknowledgements",[Acknowledgements]),("authors-information",[Authors' information]),("code-availability",[Code availability]),("materials-availability",[Materials availability]))
    if named or items.any(x=>has(safe(x.first()))) or has(safe("consent-to-participate")){
      heading(numbering:none,[Declarations])
      for (k,label) in items{
        let content=safe(k)
        if has(content) or (k=="ethics-approval" and has(safe("consent-to-participate"))) or (named and k not in ("authors-information","code-availability","materials-availability")){
          heading(numbering:none,level:2,label)
          if has(content){content;parbreak()}
          if k=="ethics-approval" and has(safe("consent-to-participate")){safe("consent-to-participate");parbreak()}
          if named and not has(content) and not (k=="ethics-approval" and has(safe("consent-to-participate"))){
            if na.contains(number-text(label)){[Not applicable.];parbreak()}
            else if k=="competing-interests" and g("conflict_status")=="none"{[The authors declare no competing interests.];parbreak()}
            else if k=="funding" and g("no_funding",default:false){[No funding was received.];parbreak()}
          }
        }
      }
    }
  }
  let abstract()={
    let parts=((("abstract-background","abstract-objectives","abstract-methods"),[Background]),(("abstract-results",),[Results]),(("abstract-conclusions",),[Conclusions]))
    if has(s("abstract")) or parts.any(x=>x.first().any(k=>has(s(k)))) or has(safe("trial-registration")){
      heading(numbering:none,[Abstract]);if has(s("abstract")){s("abstract");parbreak()}
      for (keys,label) in parts{let v=keys.map(s).filter(has).join([ ]);if has(v){field([#label:],v)}}
      if has(safe("trial-registration")){field([Trial registration:],safe("trial-registration"))}
    }
    if meta.keywords_list.len()>0{field([Keywords:],meta.keywords_list.join("; "))}
  }
  let bodypart(k,label)=if has(s(k)){let v=s(k);if not v.at("children",default:(v,)).any(e=>e.func()==heading and e.depth==1){heading(label)};v;parbreak()}
  let ai()=if has(safe("ai-declaration")){heading(level:2,numbering:none,[AI use in methods]);safe("ai-declaration");parbreak()}
  let body()={
    let doc=s("body")
    let nodes=if has(doc){doc.at("children",default:(doc,))}else{()}
    let method=nodes.position(e=>e.func()==heading and e.depth==1 and lower(number-text(e.body)) in ("methods","materials and methods","methodology","research methods"))
    if method!=none{
      let next=nodes.slice(method+1).position(e=>e.func()==heading and e.depth==1)
      let stop=if next==none{nodes.len()}else{method+1+next}
      bodypart("introduction",[Background])
      nodes.slice(0,method+1).join();if has(s("methods")){s("methods");parbreak()}
      nodes.slice(method+1,stop).join();ai();nodes.slice(stop).join()
    }else{
      bodypart("introduction",[Background]);bodypart("methods",[Methods]);if has(s("methods")){ai()}
      doc;parbreak();if not has(s("methods")) and has(safe("ai-declaration")){heading(numbering:none,[AI use declaration]);safe("ai-declaration");parbreak()}
    }
    bodypart("results",[Results]);bodypart("discussion",[Discussion]);bodypart("conclusions",[Conclusions])
    
    s("tables");s("figures");part("figure-legends",[Figure legends])
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:(..a)=>if a.pos().len()==1{[Appendix #numbering("A",a.pos().first())]}else{numbering("A.1",..a.pos())},supplement:[Appendix])
    let doc=s("appendix")
    if not doc.at("children",default:(doc,)).any(e=>e.func()==heading and e.depth==1){heading[Additional material]}
    doc;parbreak()
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:style-size,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let supplement()={
    counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0)
    set figure(numbering:"S1");set math.equation(numbering:"(S1)")
    part("supplementary",[Supplementary information]);part("supplementary-references",[Supplementary references])
  }
  if mode=="title"{title-record()}
  else if mode=="cover"{title();if named{part("cover-letter",[Cover letter])}}
  else if mode=="supplement"{title-record();[The Ultrasound Journal];parbreak();supplement();references()}
  else{
    title-record()
    abstract();body();appendix()
    part("abbreviations",[Abbreviations]);declarations()
    references();part("supplementary-legends",[Supplementary information captions])
    if mode=="complete"{supplement();if named{part("cover-letter",[Cover letter])}}
    else{if has(s("supplementary")) or has(s("supplementary-references")){[Supplementary information is supplied separately.];parbreak()};if named and has(s("cover-letter")){[The cover letter is supplied separately.]}}
  }
}
