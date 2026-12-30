#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let authors = if meta.is_blind { () } else { meta.authors }
  let get(k) = meta.at(k, default: "")
  set document(title: if meta.title in ("", none, []) { "Untitled manuscript" } else { meta.title }, author: authors.map(a => a.name))
  set page(paper:"us-letter",margin:(x:1.85in,top:1.75in,bottom:1.6in),numbering:"1")
  set text(font: ("Latin Modern Roman", "New Computer Modern")+latin-serif, size:10pt,lang:"en",region:"US",top-edge:1em,bottom-edge:0pt)
  set par(leading:2pt,spacing:2pt,first-line-indent:(amount:15pt,all:true),justify:true)
  set heading(numbering:"1.1")
  show heading:set block(sticky:true,above:11pt,below:6pt)
  show heading:set text(size:10pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  let statements=env-kinds.filter(k=>k!="proof" and k!="algorithm")
  let section-number(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),n)
  let shared(n)=numbering("1.1",calc.max(1,counter(heading).get().first()),calc.max(1,statements.map(k=>counter(figure.where(kind:k)).get().first()).sum()))
  set math.equation(numbering:n=>[(#section-number(n))],number-align:right)
  show figure.where(kind:"theorem"):set figure(numbering:shared)
  show figure.where(kind:"lemma"):set figure(numbering:shared)
  show figure.where(kind:"proposition"):set figure(numbering:shared)
  show figure.where(kind:"corollary"):set figure(numbering:shared)
  show figure.where(kind:"definition"):set figure(numbering:shared)
  show figure.where(kind:"example"):set figure(numbering:shared)
  show figure.where(kind:"remark"):set figure(numbering:shared)
  show heading.where(level:1):it=>{
    counter(math.equation).update(0)
    for k in statements{counter(figure.where(kind:k)).update(0)}
    it
  }
  set figure.caption(separator: [. ])
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set align(center)
  show figure.caption:set text(size:10pt)
  set table(inset:2pt)
  show regex("[!-~]{48,}"):s=>s.text.clusters().chunks(9).map(x=>x.join("")).join(sym.zws)
  block(sticky:true,above:20pt,below:12pt,align(center,text(size:17.28pt,meta.title)))
  if authors.len()>0 {block(sticky:true,below:12pt,align(center,text(size:12pt,authors.map(a=>a.name).join(", ",last:" and "))))}
  pdf.artifact(line(length:100%,stroke:.5pt))
  align(center,[Submission for publication in #smallcaps[Opuscula Mathematica]])
  pdf.artifact(line(length:100%,stroke:.5pt))
  if "abstract" in slots{block(above:7pt,below:5pt,{set par(first-line-indent:0pt);[#strong[Abstract.] #slots.abstract]})}
  if meta.keywords_list.len()>0 {block(above:4pt,{set par(first-line-indent:0pt);[#strong[Keywords:] #meta.keywords_list.join(", ").]})}
  if get("msc_primary")!="" {block(above:4pt,{set par(first-line-indent:0pt);[#strong[Mathematics Subject Classification (2020):] #get("msc_primary").]})}
  slots.body
  if "appendix" in slots {
    counter(heading).update(0)
    counter(math.equation).update(0)
    set heading(numbering:"A.1",supplement:[Appendix])
    show heading.where(level:1):h=>context {
      let n=counter(heading).get().first()
      block(above:10pt,below:3pt,sticky:true,align(center,strong([Appendix #numbering("A",n). #h.body])))
    }
    set math.equation(numbering:n=>[(#numbering("A.1",calc.max(1,counter(heading).get().first()),n))])
    let appnum(n)=numbering("A.1",calc.max(1,counter(heading).get().first()),calc.max(1,statements.map(k=>counter(figure.where(kind:k)).get().first()).sum()))
    show figure.where(kind:"theorem"):set figure(numbering:appnum)
    show figure.where(kind:"lemma"):set figure(numbering:appnum)
    show figure.where(kind:"proposition"):set figure(numbering:appnum)
    show figure.where(kind:"corollary"):set figure(numbering:appnum)
    show figure.where(kind:"definition"):set figure(numbering:appnum)
    show figure.where(kind:"example"):set figure(numbering:appnum)
    show figure.where(kind:"remark"):set figure(numbering:appnum)
    let nodes=slots.appendix.at("children",default:(slots.appendix,))
    if not nodes.any(e=>e.func()==heading and e.depth==1){heading[Appendix]}
    for e in nodes{if e.func()==heading and e.depth==1{counter(math.equation).update(0);for k in statements{counter(figure.where(kind:k)).update(0)}};e}
  }
  if not meta.is_blind{for (k,label) in (("acknowledgements","Acknowledgements"),("funding","Funding"),("author-contributions","Author contributions")){if k in slots{heading(numbering:none,level:1,outlined:false)[#label];slots.at(k)}}}
  if slots.bibliography not in (none,[],[ ]) or slots.at("bib_manual",default:none) not in (none,[],[ ]) { heading(numbering: none)[References]; if slots.bibliography not in (none,[],[ ]){render-bib(slots.bibliography,size:10pt,leading:2pt,entry-spacing:2pt)}else{slots.bib_manual} }
  if not meta.is_blind {
    for a in authors {
      let unit = a.at("affiliation_list",default:()).map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(u=>u!="").dedup().join("; ")
      let address = a.at("address", default: "")
      let mail = a.at("email", default: "")
      let current=a.at("present_address",default:"")
      let note=a.at("note",default:"")
      let orcid=a.at("orcid",default:"")
      let corresponding=a.at("corresponding",default:false)
      if unit not in ("",none) or address != "" or mail != "" or current!="" or note!="" or orcid!="" or corresponding {
        block(text(size: 9pt)[#text(size:10pt,[#a.name#if corresponding{[ (corresponding author)]}]) #if unit not in ("",none) { linebreak();unit }#if address != "" { linebreak();address }#if mail != "" { linebreak(); [#emph[Email address:] #link("mailto:" + mail, mail)] }#if current!="" {linebreak();[#emph[Current address:] #current]}#if note!=""{linebreak();note}#if orcid!=""{linebreak();[ORCID: #orcid]}])
      }
    }
    slots.at("author-contact",default:[])
    slots.at("author-notes",default:[])
    slots.at("author-note",default:[])
    slots.at("present-address",default:[])
  }
}
