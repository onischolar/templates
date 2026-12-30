#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults.with(quote-inset:(left:.5in,right:0pt))
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(x)=x not in (none,[],[ ],"")
  let mode=g("document_part",d:"main")
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  let lead=15.6pt
  set document(title:meta.title,author:authors.map(a=>a.name),keywords:meta.keywords_list)
  set page(paper:"a4",margin:1in,numbering:"1",number-align:top+right)
  set text(font:latin-serif,size:12pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),justify:false,leading:lead,spacing:lead)
  set block(spacing:lead)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:lead,below:lead,sticky:true)
  show heading.where(level:1):set align(center)
  show heading.where(level:3):set text(style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(level:4):set block(inset:(left:.5in))
  show figure.where(kind:image):set figure.caption(position:top)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  show figure.caption:set par(first-line-indent:0pt,justify:false,leading:lead,spacing:lead)
  show figure.caption:c=>context if c.kind in (image,table){
    block(width:100%,sticky:true,align(left,[#strong[#c.supplement #c.counter.display(c.numbering)]#linebreak()#emph(c.body)]))
  }else{c}
  set figure(gap:6pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:8pt,spacing:8pt)
  show footnote.entry:e=>context if not query(<meth-table-note>).any(m=>m.value.loc==e.note.location()){e}
  let table-body(body,note:none)=context{
    let owner=here()
    let tc=counter("meth-table-note-count")
    tc.update(0)
    {
      show footnote:f=>context{
        tc.step()
        context{
          let mark=numbering("a",tc.get().first())
          [#metadata((owner:owner,loc:f.location(),mark:mark,body:f.body))<meth-table-note>#super(mark)]
        }
      }
      body
    }
    if note!=none{block(width:100%,above:3pt,{show regex("^Note\\."):emph;note})}
    context{
      let notes=query(<meth-table-note>).map(m=>m.value).filter(e=>e.owner==owner)
      for e in notes{block(width:100%,above:3pt,[#super(e.mark) #e.body])}
      if notes.len()>0{counter(footnote).update(n=>calc.max(0,n - notes.len()))}
    }
  }
  show:oni-figures.with(layout:p=>if p.kind==table{
    p.words
    if p.above{p.captions;v(4pt,weak:true)}
    table-body(p.body,note:p.note)
    if not p.above{v(4pt,weak:true);p.captions}
    p.footnotes
  }else{oni-figure-layout(p)})
  let section(k,label)=if has(s(k)){heading(numbering:none,label);s(k);parbreak()}
  let title()=if has(meta.title){block(width:100%,sticky:true,align(center,{set par(first-line-indent:0pt,justify:false);meta.title}))}
  let units(a)=a.at("affiliation_list",default:()).map(u=>{
    let v=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    v
  }).filter(has).dedup()
  let title-information()=if named{
    set par(first-line-indent:0pt)
    let affs=authors.map(units).flatten().dedup()
    let ns(a)=units(a).map(u=>str(affs.position(x=>x==u)+1)).join(",")
    if authors.len()>0{align(center,authors.map(a=>[#a.name#if a.at("corresponding",default:false){text("*")}#if has(ns(a)){super(ns(a))}]).join(", "))}
    for (i,u) in affs.enumerate(){block([#super(str(i+1)) #u])}
    for a in authors{
      if has(a.at("orcid",default:"")){let u=if a.orcid.starts-with("https://"){a.orcid}else{"https://orcid.org/"+a.orcid};block([#a.name — ORCID: #link(u)])}
      if a.at("corresponding",default:false){block([*Correspondence:* #a.name#if has(a.at("address",default:"")){[, #a.address]}#if has(a.at("email",default:"")){[, #a.email]}])}
      if has(a.at("present_address",default:"")){block([Present address — #a.name: #a.present_address])}
    }
    section("contact-details",[Correspondence address])
    section("acknowledgements",[Acknowledgments])
    section("funding",[Funding])
    section("competing-interests",[Competing interests])
    section("author-contributions",[Author contributions])
    section("ethics",[Ethics])
    section("reviewer-suggestions",[Suggested reviewers])
    section("author-note",[Other information])
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:12pt,leading:lead,entry-spacing:lead,hanging-indent:.5in)}else{s("bib_manual")}
  }
  let apx()=if has(s("appendix")){
    counter(heading).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>{counter(figure.where(kind:image)).update(0);counter(figure.where(kind:table)).update(0);context block(width:100%,sticky:true,align(center,strong([Appendix #counter(heading).display("A")#linebreak()#h.body])))}
    set figure(numbering:n=>numbering("A",calc.max(1,counter(heading).get().first()))+str(n))
    let c=s("appendix")
    if not c.at("children",default:(c,)).any(x=>x.func()==heading and x.at("depth",default:1)==1){heading(level:1)[Appendix]}
    c
  }
  let supp()={set figure(numbering:"S1");section("supplementary",[Supplementary material]);section("supporting-information",[Supporting information])}
  if mode=="title"{title();title-information();return}
  if mode=="cover"{if named{title();title-information();section("cover-letter",[Cover letter])};return}
  if mode=="supplement"{pagebreak(weak:true);title();supp();return}
  if mode=="complete" and named{title();title-information();pagebreak(weak:true)}
  let lines=g("line_numbers",d:true)
  set par.line(numbering:if lines{"1"}else{none},numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  if has(g("running_head")){block(width:100%,sticky:true,{set par(first-line-indent:0pt);g("running_head")})}
  title()
  if named and mode=="main"{title-information()}
  if has(s("abstract")){heading[Abstract];block({set par(first-line-indent:0pt);s("abstract")})}
  if meta.keywords_list.len()>0{block(width:100%,{set par(first-line-indent:0pt);[#emph[Keywords:] #meta.keywords_list.join(", ")]})}
  if has(s("body")){s("body")}
  s("tables");s("figures")
  if has(s("ethics-blind")){section("ethics-blind",[Ethics])}
  if has(s("data-availability-blind")){section("data-availability-blind",[Data availability])}
  if named{section("data-availability",[Data availability])}
  refs();apx()
  if mode=="complete"{if has(s("supplementary")) or has(s("supporting-information")){pagebreak(weak:true);supp()};if named{section("cover-letter",[Cover letter])}}
  else if has(s("supplementary")) or has(s("supporting-information")){block(emph[Supplementary material is supplied separately.])}
}
