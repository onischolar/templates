#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,"",[],[ ],())
  let safe(k)=s(if meta.is_blind{k+"-blind"}else{k})
  let out=g("document_part",d:"main")
  let review=g("article_type",d:"original")=="review"
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let orgs=authors.map(units).flatten().dedup()
  let size=if g("font_size",d:"12")=="10"{10pt}else{12pt}
  let lead=size*1.3
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:3cm,y:2.54cm),numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,lang:"en",size:size,top-edge:size,bottom-edge:0pt)
  set par(leading:lead,spacing:lead,first-line-indent:0pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:size,weight:"bold")
  show heading:set block(above:lead+8pt,below:lead,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"1",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set figure.caption(separator:[. ])
  show figure.caption:set block(width:100%)
  set table(align:left+top,inset:(x:4pt,y:4pt))
  show table.cell:set par(leading:lead,spacing:lead,first-line-indent:0pt)
  let field(l,v,level:1)=if has(v){heading(numbering:none,level:level,l);v;parbreak()}
  let pair(l,v)=if has(v){block(width:100%,[#strong(l): #v])}
  let title()={
    if has(meta.title){block(width:100%,sticky:true,text(size:16pt,weight:"bold",meta.title))}
    if named{
      if authors.len()>0{
        block(width:100%,authors.map(a=>{
          let mark=units(a).map(u=>str(orgs.position(v=>v==u)+1)).join(",")
          [#a.name#if has(mark){super(mark)}#if a.at("corresponding",default:false){super("*")}]
        }).join(", "))
      }
      for (i,u) in orgs.enumerate(){block([#super(str(i+1)) #u])}
      let ca=authors.filter(a=>a.at("corresponding",default:false))
      if ca.len()==0{let e=authors.filter(a=>has(a.at("email",default:"")));ca=e.slice(0,calc.min(1,e.len()))}
      for a in ca{pair([Corresponding author],a.name);pair([Email],a.at("email",default:""));pair([Address],a.at("address",default:""))}
      pair([Postal address],g("correspondence_address"))
      pair([Telephone],g("telephone"))
      for a in authors{
        if has(a.at("orcid",default:"")){pair([ORCID],[#a.name — #a.orcid])}
        if has(a.at("present_address",default:"")){pair([Present address],[#a.name — #a.present_address])}
      }
      s("author-note")
    }
  }
  let abstract()={
    let groups=(("abstract-objective",[OBJECTIVE]),("abstract-methods",[METHODS]),("abstract-results",[RESULTS]),("abstract-conclusions",[CONCLUSIONS]))
    let parts=groups.filter(p=>has(s(p.first())))
    if has(s("abstract")) or parts.len()>0{
      heading(numbering:none)[Abstract]
      if has(s("abstract")){s("abstract");if parts.len()>0{if review{[ ]}else{parbreak()}}}
      for (k,l) in parts{
        if review{s(k);[ ]}else{pair(l,s(k))}
      }
    }
    if has(safe("trial-registration")){pair([Trial registration],safe("trial-registration"))}
    if meta.keywords_list.len()>0{pair([Keywords],meta.keywords_list.join("; "))}
  }
  let statements()={
    if named{
      field([Acknowledgements],s("acknowledgements"))
      field([Author contributions],s("author-contributions"))
    }
    heading(numbering:none)[Statements and Declarations]
    for (k,l) in (("ethics",[Ethical considerations]),("consent",[Consent to participate]),("consent-publication",[Consent for publication]),("competing-interests",[Declaration of conflicting interest]),("funding",[Funding statement]),("data-availability",[Data availability])){
      heading(numbering:none,level:2,l)
      if has(safe(k)){safe(k)}else{[Not applicable]}
      parbreak()
    }
    field([AI disclosure],safe("ai-declaration"),level:2)
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:size,leading:lead,entry-spacing:lead)}
    else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context block(width:100%,sticky:true,[Appendix #numbering("A",counter(heading).at(h.location()).first()). #h.body])
    let a=s("appendix")
    let items=a.at("children",default:(a,))
    if not items.any(x=>x.func()==heading and x.depth==1){heading[Additional material]}
    a
  }
  let capture(content,source-only:false)={
    show figure.where(kind:image):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let item=if p==none{(n:n,supplement:f.supplement,body:f.body,title:if f.caption==none{none}else{f.caption.body},note:none,translated:none,footnotes:())}
      else{(n:n,supplement:f.supplement,body:p.body,title:p.title,note:p.note,translated:p.translated,footnotes:p.footnotes)}
      pdf.artifact([#metadata(item)<sp-art>])
      if not source-only{block(width:100%,above:6pt,below:6pt,text(fill:red,[Insert #item.supplement #item.n here.]))}
    }
    if source-only{
      show selector(text).or(heading,math.equation,raw,ref,list,enum,parbreak,quote,line,rect):none
      show figure.where(kind:table):none
      show table:none
      show footnote:f=>context{pdf.artifact([#metadata(f.location())<sp-source-note>])}
      pdf.artifact(content)
    }else{content}
  }
  show footnote.entry:e=>context if out!="figures" or not query(<sp-source-note>).any(m=>m.value==e.note.location()){e}
  let replay(legends:false)=context{
    let items=query(<sp-art>).map(m=>m.value)
    if items.len()>0 and legends{heading(numbering:none)[Figure legends]}
    for (i,p) in items.enumerate(){
      if i>0 and not legends{pagebreak(weak:true)}
      if not legends{align(center,p.body)}
      if has(p.title){block(width:100%,above:6pt,below:4pt,sticky:true,[*#p.supplement #p.n.* #p.title])}
      if has(p.translated){block(p.translated)}
      if has(p.note){block(p.note)}
      p.footnotes
    }
  }
  let main-body()={s("body");s("tables");s("figures");appendix()}
  let supplement()=if has(s("supplementary")){heading(numbering:none)[Supplementary material];s("supplementary")}
  if out=="cover"{title();field([Cover letter],s("cover-letter"));return}
  if out=="title"{title();abstract();return}
  if out=="figures"{set footnote.entry(separator:none);capture(main-body(),source-only:true);replay();s("figure-legends");return}
  if out=="supplement"{supplement();refs();return}
  set par.line(numbering:if g("line_numbers",d:true){"1"}else{none},numbering-scope:"document",number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  title()
  abstract()
  if out=="main"{capture(main-body())}else{main-body()}
  statements()
  refs()
  if out=="main"{replay(legends:true)}
  field([Additional figure legends],s("figure-legends"))
  if out=="complete"{
    if has(s("supplementary")){pagebreak(weak:true);supplement()}
    if named and has(s("cover-letter")){pagebreak(weak:true);field([Cover letter],s("cover-letter"))}
  }else if has(s("supplementary")){block[Supplementary material is supplied separately.]}
}
