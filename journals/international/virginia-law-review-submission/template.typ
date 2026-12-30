#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  show:oni-figures
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"us-letter",margin:1in,numbering:"1",number-align:top+right)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set block(spacing:15.6pt)
  set heading(numbering:(..ns)=>numbering(("I.","A.","1.","i.").at(calc.min(ns.pos().len(),4)-1),ns.pos().last()))
  show heading:set text(size:12pt,weight:"regular")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:1):it=>{smallcaps(it)}
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set block(inset:(left:.25in))
  show heading.where(level:4):set block(inset:(left:.5in))
  set footnote.entry(separator:line(length:30%,stroke:.5pt),clearance:12pt,gap:4pt)
  show footnote.entry:set text(size:12pt)
  show footnote.entry:set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  set math.equation(numbering:"(1)")
  show figure:set block(above:12pt,below:12pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let section(k,label)=if has(s(k)){heading(numbering:none,outlined:false,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,{set par(first-line-indent:0pt,justify:false);upper(meta.title)}))}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup().join("; ")
  let identity()=if named{
    set par(first-line-indent:0pt,spacing:7pt)
    for a in authors{
      block(width:100%,{
        a.name
        for v in (aff(a),a.at("address",default:""),a.at("email",default:""),a.at("phone",default:""),a.at("orcid",default:"")){if has(v){linebreak();v}}
        if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
      })
    }
    for (k,label) in (("correspondence_address","Mailing address"),("telephone","Daytime telephone"),("word_count_including","Word count including footnotes"),("footnote_word_count","Footnote word count")){
      if has(g(k)){block([#label: #g(k)])}
    }
    section("contact-details",[Correspondence])
  }
  let declarations()=if named{
    section("author-note",[Author note]);section("acknowledgements",[Acknowledgments]);section("funding",[Funding]);section("competing-interests",[Competing interests]);section("author-contributions",[Author contributions]);section("data-availability",[Data availability]);section("ethics",[Ethics])
  }
  let public()=if not named{section("data-availability-blind",[Data availability]);section("ethics-blind",[Ethics])}
  let abstract()=if has(s("abstract")) or meta.keywords_list.len()>0{
    title()
    if has(s("abstract")){heading(numbering:none,outlined:false)[Abstract];s("abstract");parbreak()}
    if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join(", ")])}
  }
  let cover()=if named{title();heading(numbering:none,outlined:false)[Cover Letter];identity();section("cover-letter",[Letter]);section("biography",[Biography])}
  let ai()={title();heading(numbering:none,outlined:false)[AI-use disclosure];s("ai-declaration");s("ai-disclosure")}
  let refs()=if has(s("bib_manual")){
    heading(numbering:none,outlined:false)[Reference list for checking]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:7pt)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,align(center,[Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let supp()={title();set figure(numbering:"S1");section("supplementary",[Supplementary material]);section("supporting-information",[Supporting information])}
  if mode=="cover"{cover();return}
  if mode=="abstract"{abstract();return}
  if mode=="ai"{ai();return}
  if mode=="references"{title();refs();return}
  if mode=="supplement"{supp();return}
  if mode=="complete" and named{cover();pagebreak(weak:true)}
  if has(s("abstract")) or meta.keywords_list.len()>0{abstract();if has(s("body")) or has(s("appendix")){pagebreak(weak:true)}}
  if has(s("body")) or has(s("appendix")) or not has(s("abstract")){title()}
  if named and mode in ("main","complete"){
    if authors.len()>0{align(center,authors.map(a=>a.name).join(" & "))}
    declarations()
  }
  if g("table_of_contents",d:false) and has(s("body")){outline(title:[Contents],indent:auto);pagebreak(weak:true)}
  counter(heading).update(0)
  if has(s("body")){s("body")}
  s("tables");s("figures");appendix();public()
  if mode=="complete"{
    if has(s("bib_manual")){refs()}
    if has(s("ai-declaration")) or has(s("ai-disclosure")){pagebreak(weak:true);ai()}
    if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supp()}
  }else{
    if has(s("bib_manual")){block(emph[Additional reference-list material is supplied separately.])}
    if has(s("ai-declaration")) or has(s("ai-disclosure")){block(emph[AI-use disclosure is supplied separately.])}
    if has(s("supplementary")) or has(s("supporting-information")){block(emph[Supplementary material is supplied separately.])}
  }
}
