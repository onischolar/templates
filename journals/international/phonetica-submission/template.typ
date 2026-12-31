#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"submission")
  let type=g("article_type",d:"research")
  let lead=15.6pt
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:0.5in,leading:lead,spacing:lead,justify:false)
  set par.line(numbering:n=>text(size:8pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:8pt) if g("line_numbers",d:true) and mode in ("submission","complete")
  set heading(numbering:(..n)=>if n.pos().len()<=3{numbering("1.1.1",..n.pos())}else{none})
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:27.6pt,below:lead,sticky:true)
  show heading.where(level:2):set text(weight:"regular")
  show heading.where(level:3):set text(weight:"regular",style:"italic")
  show heading.where(level:4).or(heading.where(level:5),heading.where(level:6)):set heading(outlined:false,bookmarked:false)
  set figure(gap:8pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:lead,spacing:lead)
  let sec(k,h)=if has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,below:lead,sticky:true,{set par(first-line-indent:0pt);align(center,strong(meta.title))})}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let corrs=au.filter(a=>a.at("corresponding",default:false))
  let corresponding=if corrs.len()>0{corrs}else{let contact=au.filter(a=>has(a.at("email",default:"")));if contact.len()>0{(contact.first(),)}else{()}}
  let identity()=if named{
    for a in au{
      let values=(aff(a)+("department","location","email","orcid","present_address","note").map(k=>a.at(k,default:""))).filter(has)
      block(width:100%,[#strong(a.name)#if a in corresponding{super("*")}#if values.len()>0{[: #values.join("; ")]}])
    }
    s("author-details");s("author-note")
  }
  let front()={
    title();identity()
    if has(g("short_title")){block([Running title: #g("short_title")])}
    if corresponding.len()>0{
      v(1fr)
      block([*Corresponding author information*])
      for a in corresponding{
        let details=("address","phone","email").map(k=>a.at(k,default:"")).filter(has)
        block([#a.name#if details.len()>0{[: #details.join("; ")]}])
      }
    }
    if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join("; ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none,outlined:false)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:0.5in)}else{s("bib_manual")}
  }
  let statement-key(k)=if named{k}else{k+"-blind"}
  let statements()={
    if type=="research" or has(s(statement-key("ethics"))) or has(s(statement-key("consent"))){
      heading(numbering:none,outlined:false)[Ethics statement]
      s(statement-key("ethics"));if has(s(statement-key("consent"))){parbreak();s(statement-key("consent"))}
    }
    if au.len()>1 or has(s(statement-key("author-contributions"))){heading(numbering:none,outlined:false)[Author contributions];s(statement-key("author-contributions"))}
    heading(numbering:none,outlined:false)[Conflict of interest statement];s(statement-key("conflicts"))
    if named{sec("acknowledgements",[Acknowledgements])}
    for (k,h) in (("funding",[Funding]),("data-availability",[Data availability]),("ai-disclosure",[AI use])){sec(statement-key(k),h)}
  }
  let caption-list(kind,k,h)=context{
    let items=query(figure.where(kind:kind)).filter(f=>f.caption!=none)
    if items.len()>0 or has(s(k)){
      heading(numbering:none,outlined:false,h)
      for f in items{
        let p=oni-parts(f)
        let t=if p!=none{p.title}else{f.caption.body}
        let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
        if has(t){block(width:100%,[#if n!=none{[#f.supplement #n. ]}#t])}
      }
      if has(s(k)){s(k)}
    }
  }
  if mode=="title"{front();return}
  if mode=="cover"{title();if named{identity();sec("cover-letter",[Cover letter])};return}
  if mode=="supplement"{title();sec("supplement",[Supplementary material]);return}
  front();pagebreak(weak:true);sec("abstract",[Abstract]);s("body");s("tables");s("figures");statements()
  if has(s("appendix")){heading(numbering:none)[Appendix];{set heading(numbering:none);s("appendix")}}
  refs();caption-list(image,"figure-legends",[Figure captions]);caption-list(table,"table-legends",[Table captions])
  if mode=="complete"{sec("supplement",[Supplementary material]);if named{sec("cover-letter",[Cover letter])}}
  else{if has(s("supplement")){block([Supplementary material is supplied separately.])};if named and has(s("cover-letter")){block([The cover letter is supplied separately.])}}
}
