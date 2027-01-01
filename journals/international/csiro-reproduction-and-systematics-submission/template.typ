#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let g(k,d:"")=meta.at(k,default:d)
  let s(k)=slots.at(k,default:none)
  let has(k)=s(k) not in (none,[],[ ])
  let mode=g("document_mode",d:"manuscript")
  let target=g("journal_profile",d:"rfd-research")
  let is-systematics=target.starts-with("is-")
  let structured=target in ("rfd-research","rfd-technical","is-research","wr-research","cp-research")
  let am=target.starts-with("am-")
  let toc-image-required=not (target.starts-with("cp-") or am)
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let private(k)=if named{k}else{k+"-blind"}
  let part(k,title,required:false)=if required or has(k){heading(numbering:none,title);if has(k){s(k)};parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.at("name",default:"")}).filter(x=>x!="").dedup()
  let all=authors.map(units).flatten().dedup()
  let corr=authors.filter(a=>a.at("corresponding",default:false))
  if corr.len()==0{let a=authors.find(a=>a.at("email",default:"")!="");if a!=none{corr=(a,)}}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:1in,numbering:"1",number-align:bottom+right)
  set text(font:latin-serif,size:12pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(leading:8.7pt,spacing:11.7pt,first-line-indent:0pt,justify:false)
  set par.line(numbering:n=>text(size:9pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if g("line_numbers",d:true) and mode in ("manuscript","review-copy")
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set block(above:17.7pt,below:8.7pt,sticky:true)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4).or(heading.where(level:5)):set text(style:"italic",weight:"regular")
  show heading.where(level:2).or(heading.where(level:3)):set align(center) if is-systematics
  show figure:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  set table(inset:4pt,align:left+top)
  set math.equation(numbering:"(1)")
  let title()=block(width:100%,below:12pt,sticky:true,text(size:14pt,weight:"bold",meta.title))
  let identity()=if named{
    block(authors.map(a=>{let marks=units(a).map(u=>numbering("A",all.position(x=>x==u)+1)).join(",");[#a.name#super(marks+if a in corr{if marks!=""{",*"}else{"*"}}else{""})]}).join([, ]))
    for (i,u) in all.enumerate(){block([#super(numbering("A",i+1)) #u])}
    for a in corr{block([*Corresponding author:* #a.name#if a.at("email",default:"")!=""{[, #a.email]}])}
    if g("journal_name")!=""{block([Journal: #g("journal_name")])}
    if has("correspondence"){s("correspondence")}
  }
  let toc()={
    heading(numbering:none)[Short summary for non-experts]
    if has("short-summary"){s("short-summary")}
    if toc-image-required or has("graphical-abstract"){
      heading(numbering:none)[Image for online table of contents]
      if has("graphical-abstract"){show figure:set figure(numbering:none,outlined:false);s("graphical-abstract")}
    }
    if named and g("toc_credit")!=""{block([Image credit: #g("toc_credit")])}
  }
  let sup()={
    for c in (figure.where(kind:image),figure.where(kind:table),math.equation,heading){counter(c).update(0)}
    set figure(numbering:n=>"S"+str(n))
    set math.equation(numbering:n=>"(S"+str(n)+")")
    part("appendix","Appendix");part("supporting-information","Supplementary material")
  }
  let refs()=if has("bibliography") or has("bib_manual"){
    heading(numbering:none)[References]
    if has("bibliography"){render-bib(s("bibliography"),size:12pt,leading:8.7pt,entry-spacing:9.7pt)}else{s("bib_manual")}
  }
  if mode=="toc"{title();toc();return}
  if mode=="cover"{title();identity();if named{part("cover-letter","Cover letter")};return}
  if mode=="supplement"{title();sup();refs();return}
  title();identity()
  heading(numbering:none)[Abstract]
  if am{
    let abstract-fields=("abstract","abstract-context","abstract-aims","abstract-taxon","abstract-methods","abstract-key-results","abstract-conclusions","abstract-implications")
    abstract-fields.filter(has).map(s).join([ ]);parbreak()
  }else{
  if has("abstract"){s("abstract");parbreak()}
  for (k,label) in (("abstract-context","Context"),("abstract-aims","Aims"),("abstract-taxon","Taxon"),("abstract-methods","Methods"),("abstract-key-results",if target=="cp-research"{"Key Results"}else{"Key results"}),("abstract-conclusions","Conclusions"),("abstract-implications","Implications")){
    if has(k) or (structured and k!=(if is-systematics{"abstract-implications"}else{"abstract-taxon"})){block([#strong(label+":") #if has(k){s(k)}])}
  }
  }
  if meta.keywords_list.len()>0{block([*Keywords:* #meta.keywords_list.join(", ")])}
  let eth=private("ethics")
  let ethics-required=is-systematics or target in ("wr-research","am-research","am-note") or has(eth)
  let methods-heading(h)=h.func()==heading and h.body in ([Methods],[Materials and Methods],[Materials and methods],[METHODS],[Methodology])
  let body=s("body")
  let bits=if body==none{()}else{body.at("children",default:(body,))}
  let eth-text()=if ethics-required{block([*Ethics statement:* #if has(eth){s(eth)}])}
  part("introduction","Introduction")
  if has("methods"){part("methods","Materials and Methods");eth-text()}
  part("results","Results")
  for x in bits{x;if not has("methods") and methods-heading(x){eth-text()}}
  if ethics-required and not has("methods") and not bits.any(methods-heading){heading(numbering:none)[Methods];eth-text()}
  part("discussion","Discussion");part("conclusion","Conclusions")
  part("tables","Tables");part("figure-legends","Figure legends");part("figures","Figures")
  for (k,label) in (("competing-interests","Conflicts of interest"),("funding","Declaration of funding"),("data-availability","Data availability statement")){part(private(k),label,required:true)}
  part(eth,"Ethics statement",required:ethics-required)
  if named{part("acknowledgements","Acknowledgements");part("author-contributions","Author contributions")}
  part(private("ai-declaration"),"Declaration of use of AI")
  refs()
  if mode=="review-copy"{
    if has("appendix") or has("supporting-information"){pagebreak(weak:true);sup()}
    if has("short-summary") or has("graphical-abstract") or (named and g("toc_credit")!=""){pagebreak(weak:true);toc()}
    if named{part("cover-letter","Cover letter")}
  }else{
    if has("appendix") or has("supporting-information"){block([Supplementary material is supplied separately.])}
    if has("short-summary") or has("graphical-abstract") or (named and g("toc_credit")!=""){block([Online table-of-contents material is supplied separately.])}
  }
}

