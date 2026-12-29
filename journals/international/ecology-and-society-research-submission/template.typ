#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let m(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],(),[ ])
  let people=if meta.is_blind{()}else{meta.authors}
  let safe(k)=if meta.is_blind{k+"-blind"}else{k}
  let part=m("document_part",d:"manuscript")
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:"en")
  set par(first-line-indent:0pt,leading:15.6pt,spacing:27.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt)
  show heading:set block(width:100%,above:31.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):upper
  show heading.where(level:2):set text(weight:"bold")
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic")
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if m("line_numbers",d:true) and part=="manuscript"
  show raw:set par.line(numbering:none)
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show table.cell:set par.line(numbering:none)
  set figure(numbering:"1",gap:6pt)
  set figure.caption(separator:[. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  set table(stroke:none,inset:4pt,align:left+top)
  show table.cell:set text(weight:"regular")
  show table.cell:set par(first-line-indent:0pt,leading:1.8pt,spacing:1.8pt)
  set math.equation(numbering:"(1)")
  let flow(x)=if has(x){x;parbreak()}
  let field(label,k)=if has(s(k)){heading(label);flow(s(k))}
  let title()={
    if has(meta.title){block(width:100%,below:15.6pt,sticky:true,align(center,strong(meta.title)))}
    for a in people{
      block(width:100%,a.name)
      let units=a.at("affiliation_list",default:()).map(u=>u.name).filter(has)
      if units.len()>0{block(width:100%,units.join("; "))}
      if has(a.at("email",default:"")){block(width:100%,a.email)}
      if has(a.at("present_address",default:"")){block(width:100%,[Present address: #a.present_address])}
    }
    if not meta.is_blind{
      field([Correspondence],"contact-details")
      field([Present address details],"present-address")
    }
  }
  let statements()={
    for (name,key) in (([Author contributions],"author-contributions"),([Acknowledgments],"acknowledgements"),([Funding],"funding"),([Competing interests],"conflict-of-interest"),([Use of artificial intelligence (AI) and AI-assisted tools],"ai-declaration"),([Data and code availability statement],"data-availability"),([Ethics approval],"ethics")){
      field(name,safe(key))
    }
  }
  let references()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[Literature Cited]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:27.6pt,hanging-indent:12.7mm)}
    else{flow(s("bib_manual"))}
  }
  let appendix()={
    if has(s("appendix")){
      counter(heading).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):h=>{
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        h
      }
      set figure(numbering:n=>numbering("A.1",calc.max(1,counter(heading).get().first()),n))
      set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
      flow(s("appendix"))
    }
    counter(figure.where(kind:table)).update(0)
    counter(figure.where(kind:image)).update(0)
    set figure(numbering:"S1")
    set math.equation(numbering:"(S1)")
    field([Additional material],"supplementary")
    field([Supplementary captions],"supplementary-caption")
  }
  if part=="portal-details"{
    title()
    field([Abstract],"abstract")
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted().join("; ")])}
    statements()
    field([Cover letter],safe("cover-letter"))
    return
  }
  if part=="appendices"{set page(margin:(top:4cm,bottom:1in,left:1in,right:1in));appendix();references();return}
  title()
  field([Abstract],"abstract")
  if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.sorted().join("; ")])}
  let body=s("body")
  let intro=s("introduction")
  if has(intro){
    let nodes=if has(body){body.fields().at("children",default:(body,))}else{()}
    let first=nodes.find(n=>n.func()==heading)
    if first!=none and lower(number-text(first.body))=="introduction"{
      for node in nodes{node;if node==first{flow(intro)}}
      parbreak()
    }else{heading[Introduction];flow(intro);flow(body)}
  }else{flow(body)}
  field([Methods],"methods")
  field([Results],"results")
  field([Discussion],"discussion")
  field([Conclusion],"conclusion")
  flow(s("conclusions"))
  flow(s("tables"));flow(s("figures"))
  statements()
  references()
  if ("appendix","supplementary","supplementary-caption").any(k=>has(s(k))){pagebreak(weak:true);appendix()}
}
