
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib, oni-bib-default

#let oni-template(meta:(:),slots:(:))={
  let keep-label(source,h) = {
    let tag=if source==none{none}else{source.at("label",default:none)}
    if tag==none{h}else{[#h#tag]}
  }
  show:oni-academic-defaults

  // Put the lower rule on the header row so it repeats with the header.
  let g(k,d:"")=meta.at(k,default:d)
  let blind=meta.is_blind
  let private(k)=if blind{""}else{g(k)}
  let author=if blind{()}else{meta.authors.map(a=>a.name)}
  let frame=(paper:"a4",margin:(left:35mm,right:20mm,top:20mm,bottom:20mm),numbering:none)
  let dt=g("degree",d:"master")
  let faces=latin-serif+zh-serif
  let centered(x,s:16pt,w:"bold",a:0pt,b:0pt)=block(above:a,below:b,width:100%,sticky:true,align(center,{
    set par(first-line-indent:0pt,justify:false,leading:4pt,spacing:4pt)
    text(font:faces,size:s,weight:w,x)
  }))
  let folio(l)={
    let q=query(<sisu-fr-main>).at(0,default:none)
    let n=counter(page).at(l).first()
    if q!=none and l.page()>=q.location().page(){str(n)}else{numbering("i",n)}
  }
  let footer(l)=centered(folio(l),s:9pt,w:"regular")
  let title(x,listed:true)=heading(x,numbering:none,outlined:listed)
  let num(..d)={
    let seq=d.pos()
    if seq.len()==1{[Chapitre #numbering("I",seq.first())]}
    else{numbering("1.1",..seq)}
  }
  let prefix(hd)=if hd.numbering==none{[]}else{[#numbering(hd.numbering,..counter(heading).at(hd.location()))#h(.65em)]}
  set document(title:meta.title,author:author)
  set text(font:faces,lang:"fr",size:12pt,top-edge:1em,bottom-edge:0pt)
  set par(justify:true,first-line-indent:(amount:1.8em,all:true),leading:9pt,spacing:9pt)
  if not blind and g("cover_pdf")!="" {oni-embed-pdf-pages(g("cover_pdf"))}
  page(..frame,header:none,footer:none,{
    if not blind { v(9mm);centered([UNIVERSITÉ DES ÉTUDES INTERNATIONALES \ DE SHANGHAI]) }
    v(26mm);centered(meta.title,s:18pt)
    if g("subtitle")!=""{centered(g("subtitle"),s:16pt,a:1em)}
    v(17mm);centered(if dt=="doctoral"{[Thèse de doctorat]}else{[Mémoire de master]},s:15pt)
    if not blind {
      v(8mm)
      block(width:100%,align(center,{
        set par(first-line-indent:0pt,justify:false,leading:10pt,spacing:10pt)
        set text(size:14pt,style:"italic")
        if private("supervisor")!="" { [préparé#(if dt=="doctoral"{"e"}else{""}) sous la direction de \ #strong(private("supervisor")) #linebreak()] }
        if private("defense_date")!="" { [#(if dt=="doctoral"{"présentée et soutenue"}else{"présenté et soutenu"}) publiquement \ le #private("defense_date") par #linebreak()] }
        strong(author.join(", "))
      }))
      if private("jury")!=""{
        v(12mm);centered([LE JURY],b:5pt)
        for line in private("jury").split("\n").filter(x=>x!=""){
          let f=line.split("|")
          centered([#strong(f.first())#if f.len()>1{[ · #f.slice(1).join("|")]}],s:14pt,w:"regular")
        }
      }
    }
  })
  set page(..frame,header:none,footer:context footer(here()),footer-descent:4mm)
  counter(page).update(1)
  set heading(numbering:num)
  show heading: h=>context {
    let sz=(16pt,15pt,14pt,12pt).at(h.level - 1,default:12pt)
    let c=[#prefix(h)#h.body]
    if h.level==1{centered(c,s:sz,a:10pt,b:18pt)}
    else{block(width:100%,sticky:true,above:12pt,below:17pt,{set par(first-line-indent:0pt);text(size:sz,weight:"bold",c)})}
  }
  if not blind and "acknowledgements" in slots {
    page(..frame,header:none,footer:none,{title([Remerciements]);slots.acknowledgements})
  }
  if "abstract" in slots {
    set text(font:zh-serif,size:10.5pt,lang:"zh")
    set par(leading:8pt,spacing:8pt,first-line-indent:(amount:2em,all:true))
    title([摘要]);slots.abstract
    if meta.keywords_list.len()>0 {block({set par(first-line-indent:0pt);[关键词：#meta.keywords_list.join("；")]})}
    pagebreak(weak:true)
  }
  if "abstract-en" in slots {
    title([Résumé]);slots.at("abstract-en")
    if meta.keywords_en_list.len()>0 {block({set par(first-line-indent:0pt);[Mots clés : #meta.keywords_en_list.join(", ")]})}
    pagebreak(weak:true)
  }
  if "abstract" in slots or "abstract-en" in slots {
    title([TABLE DES MATIÈRES],listed:false)
    context for hd in query(heading).filter(x=>x.outlined and x.level<=3) {
      block(link(hd.location(),pad(left:(hd.level - 1)*3em,{
        set par(first-line-indent:0pt,leading:9pt,spacing:9pt)
        let body=if hd.body==[Remerciements]{[REMERCIEMENTS]}else{hd.body}
        [#prefix(hd)#body#if hd.body!=[Remerciements]{[#box(width:1fr,repeat[.])#folio(hd.location())]}]
      })))
    }
    pagebreak(weak:true)
  }
  counter(page).update(1)
  [#metadata(none)<sisu-fr-main>]
  let cjk=regex("[\p{Han}\u{3000}-\u{303f}]+")
  show cjk: set text(font:zh-serif,size:10.5pt,lang:"zh")
  show quote.where(block:true): q=>block(inset:(x:5em),{
    set text(font:faces,size:10.5pt)
    set par(justify:true,first-line-indent:0pt,leading:3pt,spacing:3pt)
    [« #q.body »]
    if q.attribution!=none {align(right,q.attribution)}
  })
  show footnote.entry:set text(font:faces,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,justify:true,leading:3pt,spacing:3pt)
  if "introduction" in slots {let intro-content=slots.introduction
    let intro-nodes=if intro-content.has("children"){intro-content.children}else{(intro-content,)}
    let intro-titled=intro-nodes.any(c=>c.func()==heading and (c.fields().at("level",default:auto)==1 or (c.fields().at("level",default:auto)==auto and c.fields().at("depth",default:1)==1)))
    if intro-titled {
      for item in intro-nodes{
        if item.func()==heading and item.depth==1{{set heading(numbering:none);item}}else{item}
      }
    }else{title([Introduction]); intro-content};pagebreak(weak:true)}
  {
    show heading.where(level:1): h=>{if h.numbering!=none{pagebreak(weak:true)};h}
    slots.body
  }
  if "conclusion" in slots {let section-content=slots.conclusion
    let section-nodes=if section-content.has("children"){section-content.children}else{(section-content,)}
    let section-titled=section-nodes.any(it=>it.func()==heading and (it.fields().at("level",default:auto)==1 or (it.fields().at("level",default:auto)==auto and it.fields().at("depth",default:1)==1)))
    if section-titled {
      pagebreak(weak:true);
      for it in section-nodes {
        if it.func()==heading and it.depth==1{{set heading(numbering:none,outlined:true);it}}else{it}
      }
    } else { pagebreak(weak:true);title([Conclusion]);slots.conclusion }}
  if slots.bibliography not in (none,[]) {
    pagebreak(weak:true);title([Bibliographie])
    let entries=slots.bib_entries.sorted(key:e=>e.at("order",default:e.index))
    if entries.len()==0{
      render-bib(slots.bibliography,size:12pt,leading:9pt,entry-spacing:9pt)
    } else {
      let digital=("webpage","broadcast","motion_picture","song","software","graphic")
      let cn=entries.filter(e=>e.lang=="zh" and e.type not in digital)
      let intl=entries.filter(e=>e.lang!="zh" and e.type not in digital)
      let web=entries.filter(e=>e.type in digital)
      set text(size:12pt,font:faces)
      {set par(first-line-indent:0pt,leading:9pt,spacing:9pt);slots.at("bib_manual", default: none)}
      if slots.at("bib_entries",default:()).any(e=>e.label!=none){
        oni-bib-default(mode:"plain",entries:slots.bib_entries,leading:9pt,entry-spacing:9pt)
      }else{
        oni-bib-default(mode:"plain",entries:intl+cn+web,leading:9pt,entry-spacing:9pt)
      }
    }
  }
  if "appendix" in slots{
    let doc=slots.appendix
    let els=if doc.func()==[].func(){doc.children}else{(doc,)}
    let is-head(x)=x.func()==heading and x.at("depth",default:1)==1
    let ap(i,label,source:none)={pagebreak(weak:true);keep-label(source,title([Annexe #numbering("I",i)#if label!=[]{[ — #label]}]))}
    let i=0
    let first=els.position(is-head)
    if first==none{i+=1;ap(i,[])}
    else{
      let prefix=els.slice(0,first)
      if prefix.len()>0 and repr(prefix.last().func())=="context"{prefix.pop()}
      els=(els.at(first),)+prefix+els.slice(first+1)
    }
    for x in els{if is-head(x){i+=1;ap(i,x.body,source:x)}else{x}}
  }
}
