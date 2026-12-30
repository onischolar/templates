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
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(leading:15.6pt,spacing:15.6pt,first-line-indent:(amount:.5in,all:true),justify:false)
  set block(spacing:15.6pt)
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:15.6pt,below:15.6pt,sticky:true)
  show heading.where(level:2):set text(style:"italic")
  show heading.where(level:3):set text(style:"italic",weight:"regular")
  set figure(numbering:"I",gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:15.6pt,spacing:15.6pt)
  show figure.caption:c=>context if c.kind in (image,table){
    block(width:100%,sticky:true,align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)]))
  }else{c}
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  set math.equation(numbering:"(1)")
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,{set par(first-line-indent:0pt,justify:false);text(weight:"bold",size:16pt,meta.title)}))}
  let aff(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let identity()=if named{
    set par(first-line-indent:0pt,spacing:8pt,leading:8pt)
    for a in authors{
      block(width:100%,{
        [#strong(a.name)#if a.at("corresponding",default:false){text("*")}]
        for u in aff(a){linebreak();u}
        if has(a.at("address",default:"")){linebreak();a.address}
        if has(a.at("email",default:"")){linebreak();[Email: #a.email]}
        if has(a.at("orcid",default:"")){linebreak();let u=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};[ORCID: #link(u)]}
        if has(a.at("present_address",default:"")){linebreak();[Present address: #a.present_address]}
      })
    }
    if authors.any(a=>a.at("corresponding",default:false)){block([*Corresponding author*])}
    section("author-positions",[Author titles])
    section("contact-details",[Correspondence])
  }
  let abstract()={
    if has(s("abstract")){heading(numbering:none)[Abstract];block({set par(first-line-indent:0pt);s("abstract")})}
    if meta.keywords_list.len()>0{block(width:100%,{set par(first-line-indent:0pt);[Keywords: #meta.keywords_list.join(", ")]})}
  }
  let private()=if named{
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("competing-interests",[Competing interests])
    section("author-contributions",[Author contributions])
    section("ethics",[Ethics])
    section("data-availability",[Data availability])
    section("ai-declaration",[AI-use disclosure])
  }
  let biography()=if named{section("author-biography",[Biographical notes]);section("author-note",[Author notes])}
  let title-page()={
    set par(leading:1.8pt,spacing:6pt)
    set block(spacing:6pt)
    show heading:set block(above:8pt,below:6pt,sticky:true)
    title();identity();abstract();private()
    if named and (has(s("author-biography")) or has(s("author-note"))){v(1fr);biography()}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let appendix()=if has(s("appendix")){
    counter(heading).update(0)
    counter(figure.where(kind:image)).update(0)
    counter(figure.where(kind:table)).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,strong([Appendix #counter(heading).display("A"). #h.body]))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let supp()={title();set figure(numbering:"S1");section("supplementary",[Supplementary material]);section("supporting-information",[Supporting information])}
  if mode=="title"{title-page();return}
  if mode=="cover"{if named{title-page();section("cover-letter",[Cover letter])};return}
  if mode=="supplement"{supp();return}
  if mode=="complete" and named{title-page();pagebreak(weak:true)}
  title()
  if named and mode=="main"{identity()}
  abstract()
  counter(heading).update(0)
  if has(s("body")){s("body")}
  s("tables");s("figures")
  if named and mode=="main"{private();biography()}
  if has(s("ethics-blind")){section("ethics-blind",[Ethics])}
  if has(s("data-availability-blind")){section("data-availability-blind",[Data availability])}
  if has(s("ai-declaration-blind")){section("ai-declaration-blind",[AI-use disclosure])}
  refs();appendix()
  if mode=="complete"{
    if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supp()}
    if named{section("cover-letter",[Cover letter])}
  }else if has(s("supplementary")) or has(s("supporting-information")){block(emph[Supplementary material is supplied separately.])}
}
