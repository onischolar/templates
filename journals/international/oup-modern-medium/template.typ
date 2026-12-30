#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let mode = "modern"
#let scale-name = "medium"
#let dims = (w:189mm,h:246mm,inside:17mm,outside:15mm,gutter:5mm,top:25pt,bottom:54pt)
#let oni-template(meta: (:), slots: (:))={
  let modern=mode=="modern"
  let traditional=mode=="traditional"
  let contemporary=not modern and not traditional; let small=scale-name=="small"
  let medium=scale-name=="medium"
  let rss=meta.at("layout",default:"standard")=="rss"
  let rss-part=meta.at("document_part",default:"main"); let has(x)=x not in (none,"",[],[ ],())
  let s(k)=slots.at(k,default:none); let rss-supp=(s("supplementary"),s("supplementary-material")).filter(has).join([#parbreak()])
  let two=not small and not rss
  let named=not meta.is_blind; let au=if named {meta.authors} else {()}
  let serif=latin-serif.slice(4); let sans=latin-sans
  let bodyfont=if modern {sans} else {serif}; let frontfont=if traditional {serif} else {sans}
  let sz=if contemporary {7.5pt} else if modern {if small or medium {8.5pt} else {8pt}} else if small {10.5pt} else if medium {8.5pt} else {9pt}
  let bodyw=dims.w - dims.inside - dims.outside
  let rule(stroke:.45pt+gray)=line(length:100%,stroke:stroke)
  let cover-space=if contemporary {33pt} else if modern and small {37pt} else if modern {26pt} else if medium or small {30pt} else {47pt}
  let place-of(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let addresses=au.map(place-of).flatten().dedup()
  let mail=au.filter(a=>a.at("corresponding",default:false) and a.at("email",default:"")!="")
  let journal=meta.at("journal",default:""); let short=if named {(if meta.at("short_title",default:"") not in (none,""){meta.short_title}else{meta.title})} else {meta.title}
  let role=meta.at("article_type",default:""); let repo=if named {meta.at("doi",default:"")} else {""}
  let pub=meta.at("publication_year",default:""); let vol=meta.at("journal_volume",default:""); let iss=meta.at("journal_issue",default:"")
  let history=if named {meta.at("public_status",default:"")} else {""}; let date-fields=("received_date","revised_date","accepted_date").filter(x=>named and meta.at(x,default:"") not in (none,""))
  let copyright=if named {slots.at("copyright",default:[])} else {[]}
  let public=if journal=="" {[]} else {[#journal#if pub!="" {[, #pub]}#if vol!="" {[, Volume #vol]}#if iss!="" {[, Issue #iss]}]}
  set document(title:if meta.title==""{"Untitled manuscript"}else{meta.title},author:au.map(a=>a.name))
  set columns(gutter:dims.gutter)
  set page(width:dims.w,height:dims.h,columns:if two {2} else {1},
    margin:(inside:dims.inside,outside:dims.outside,top:dims.top,bottom:dims.bottom),
    header-ascent:4pt,footer-descent:21pt,
    header:context {
      let n=counter(page).get().first()
      let odd=calc.odd(n)
      set text(font:frontfont,size:if traditional {8.5pt} else {8pt},style:"italic")
      set par(first-line-indent:0pt,leading:2.8pt,spacing:0pt)
      if n>1 {
        let fields=(journal,if pub!="" {str(pub)} else {""},if vol!="" {"Volume "+str(vol)} else {""},if iss!="" {"Issue "+str(iss)} else {""})
        let joined=fields.filter(x=>x!=none and x!="").join(", "); let raw=if odd and short!=none and short!="" {short} else if joined==none {""} else {joined}
        let lim=if small {38} else {49}; let value=if raw.clusters().len()>lim {raw.clusters().slice(0,lim - 1).join("")+"…"} else {raw}
        let labels=if odd {(value,strong(str(n)))} else {(strong(str(n)),value)}
        grid(columns:if odd {(1fr,auto)} else {(auto,1fr)},align:(left,right),gutter:8pt,..labels)
        v(3pt); rule()
      }
    },
    footer:context {
      let n=counter(page).get().first()
      if n==1 and copyright!=[] {
        set par(first-line-indent:0pt,leading:2.6pt)
        rule();v(3pt);text(font:frontfont,size:6pt,copyright)
      }
    })
  set text(font:bodyfont,size:sz,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt)
  let pitch=if contemporary {10.5pt} else if modern {if small {12pt} else if medium {11.5pt} else {11pt}} else if small {12.5pt} else if medium {10pt} else {11.5pt}; let lead=pitch - .8 * sz
  set par(leading:lead,spacing:lead,first-line-indent:(amount:12pt,all:false),justify:true)
  show regex("\\S{33,}"): t=>t.text.clusters().chunks(6).map(c=>c.join("")).join(sym.zws)
  let secnums=if rss {true}else{meta.at("number_sections",default:false)}; set heading(numbering:if secnums {"1.1"} else {none})
  show heading: set text(font:frontfont,size:if contemporary or (modern and small) {11pt} else if traditional and medium {9pt} else {10pt},weight:"bold"); show heading: set par(first-line-indent:0pt,justify:false)
  show heading: set block(above:16pt,below:if contemporary {5pt} else if traditional and not small {if medium {6.5pt} else {3pt}} else {4pt},sticky:true); show heading: set align(if traditional {center} else {left})
  show heading.where(level:2): set text(size:if modern {9pt} else if traditional and not small and not medium {11pt} else {10pt},weight:if modern {"regular"} else {"bold"}); show heading.where(level:3): set text(size:if contemporary {9pt} else if traditional and small {10pt} else {sz},style:if contemporary {"italic"} else {"normal"},weight:if contemporary or (traditional and medium) {"regular"} else {"bold"})
  show heading.where(level:2): set block(above:11pt,below:if traditional {3pt} else {2pt}); show heading.where(level:3): set block(above:11pt,below:3pt)
  show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set block(above:6pt,below:3pt); show heading.where(level:4).or(heading.where(level:5)).or(heading.where(level:6)).or(heading.where(level:7)).or(heading.where(level:8)).or(heading.where(level:9)): set text(size:sz,weight:"regular")
  set math.equation(numbering:"(1)")
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),numbering(e.numbering,..counter(math.equation).at(e.location())))}
    else {it}
  }
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: set text(font:if traditional {serif} else {sans},size:if contemporary {7.5pt} else {8pt})
  show figure.caption: set par(first-line-indent:0pt,leading:3.5pt,justify:false)
  show figure.caption: it=>context {
    let caption=if it.numbering==none {it.body} else {[#strong[#it.supplement #it.counter.display(it.numbering).] #it.body]}
    if it.kind == table { block(width:100%,sticky:true,align(left,caption)) } else { block(width:100%,align(left,caption)) }
  }
  let tab-rule=if contemporary {(dash:(.5pt,1.5pt),thickness:.5pt,paint:black)} else {.45pt}
  set table(inset:(x:3pt,y:3pt),stroke:(_,y)=>(top:if y==0 {tab-rule},bottom:if y==0 {tab-rule}))
  show: doc=>if rss{oni-academic-defaults(doc)}else{doc}
  let oup-table(it,floating:false)=context {
    let owner=here()
    let initial=counter(footnote).at(owner).first()
    let ctr=counter("oup-table-notes")
    block(width:100%,breakable:true,stroke:(bottom:tab-rule),{
      set footnote(numbering:if floating {n=>str(calc.max(1,n - initial))}else{"1"})
      show footnote: f=>context {ctr.step();context {
        let n=str(ctr.get().first() - ctr.at(owner).first())
        [#super(n)#metadata((owner:owner,n:n,loc:f.location(),body:f.body)) <oup-tab-note>]
      }}
      align(center,it)
    })
    if not floating {for t in query(<oup-tab-note>).filter(t=>t.value.owner==owner) {
      block(above:2pt,align(left,text(size:7pt)[#super(t.value.n)#h(.3em)#t.value.body]))
    }}
  }
  show figure.where(kind:table): f=>if rss{f}else{
    show table: t=>oup-table(t,floating:f.scope=="parent" and f.placement!=none)
    f
  }
  show table: set text(size:if contemporary {8pt} else {8.5pt})
  show table: set par(first-line-indent:0pt,leading:3pt)
  let nn(l)=context str(counter(footnote).at(l).first() - query(selector(<oup-tab-note>).before(l)).len())
  show footnote: f=>if rss {f}else{context {
    let l=f.location();let e=query(<oup-fn-target>).find(x=>x.value==l)
    if e==none {super(nn(l))} else {link(e.location(),super(nn(l)))}
  }}
  show footnote.entry: f=>if rss {f}else{context {
    let l=f.note.location()
    if not query(<oup-tab-note>).any(t=>t.value.loc==l) {
      set text(font:serif,size:if contemporary {6pt} else {7pt})
      set par(first-line-indent:0pt,leading:3.2pt)
      [#metadata(l) <oup-fn-target>#link(l,super(nn(l)))#h(.32em)#f.note.body]
    }
  }}
  set footnote.entry(separator:line(length:100%,stroke:.4pt),clearance:9pt,gap:4pt)
  show raw: set text(font:mono-stack,size:7.5pt)
  show raw.where(block:true): oni-raw-block
  let metadata-front={
    set text(font:frontfont,size:if contemporary {8pt} else {7pt})
    set par(first-line-indent:0pt,leading:3.5pt,spacing:3pt,justify:false)
    let data={
      if public!=[] {block(emph(public))}
      if repo!="" {block(link("https://doi.org/"+repo,repo))}
      if history!="" {block(history)}
      if role!="" {block(strong(role))}
    }
    let badge=slots.at("society-logo",default:[])
    if contemporary {
      block(width:100%,stroke:(left:3pt+gray),inset:(left:9pt),{
        grid(columns:(1fr,55pt),gutter:8pt,data,badge)
      })
    } else {
      grid(columns:(1fr,55pt),gutter:8pt,data,badge)
      v(5pt);rule()
    }
  }
  let authorline(a)={
    let ids=place-of(a).map(x=>str(addresses.position(v=>v==x)+1)).join(",")
    let sign=ids+if a.at("corresponding",default:false) {"*"} else {""}
    let id=a.at("orcid",default:"")
    [#a.name#if sign!="" {super(sign)}#if id!="" {h(.2em);super(link("https://orcid.org/"+id,[iD]))}]
  }
  let brief(title,doc)={
    align(if modern {left} else {center},block(sticky:true,text(font:frontfont,weight:"bold",size:if modern {13pt} else if contemporary {12pt} else {11.5pt},title)))
    v(4.5pt)
    block({
      set text(font:frontfont,weight:"bold",size:if modern and not medium {9.5pt} else if modern {9pt} else if contemporary {8pt} else {9.75pt})
      set par(first-line-indent:0pt,leading:if contemporary {5.1pt} else if modern {4.3pt} else {4pt},justify:not small)
      doc
    })
  }
  let rss-alt(c,title)={
    if c.func()==image {
      let a=c.at("alt",default:none)
      if a!=none and a!="" and a!=number-text(title) {(a,)}else{(none,)}
    }else{
      let xs=if c.has("children"){c.children}else if c.has("body"){(c.body,)}else if c.has("child"){(c.child,)}else{()}
      xs.map(x=>rss-alt(x,title)).flatten()
    }
  }
  let rss-images(it)={
    let p=oni-parts(it); it
    let vals=rss-alt(if p==none{it.body}else{p.body},if p==none{if it.caption==none{none}else{it.caption.body}}else{p.title})
    let alts=vals.filter(v=>v!=none)
    if alts.len()>0{block(above:4pt,align(left,text(size:8pt,[*Alt text:* #alts.join("; ")])))}
    if alts.len()==0 or vals.any(v=>v==none){block(above:4pt,align(left,text(size:8pt,[*Alt text:* Add a distinct image description before submission.])))}
  }
  show figure.where(kind:image):it=>if rss{rss-images(it)}else{it}
  let front={
    set text(font:frontfont,lang:meta.lang_code)
    set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    v(if traditional {2pt} else {5pt}); metadata-front
    v(cover-space)
    let sub=meta.at("subtitle",default:"")
    if sub!="" and not traditional {block(sticky:true,text(size:if small {12pt} else {14pt},sub));v(if contemporary {11pt} else {8pt})}
    align(if modern {left} else {center},block(sticky:true,text(size:if traditional {21pt} else {20pt},weight:"bold",meta.title)))
    if au.len()>0 {
      v(if traditional {14pt} else {10pt})
      align(if modern {left} else {center},block(sticky:true,text(size:if contemporary {12pt} else {11pt},weight:if modern {"bold"} else {"regular"},au.map(authorline).join([, ],last:[ and ]))))
      if modern {rule()}
      set text(size:8pt)
      if addresses.len()>0 {v(if contemporary {15pt} else if modern {8pt} else {10pt})}
      for (i,p) in addresses.enumerate() {
        if i>0 {v(if contemporary {7pt} else {3pt})}
        align(if modern {left} else {center},block[#super(str(i+1))#p])
      }
      if mail.len()>0 {v(if contemporary {10pt} else {8pt})}
      for a in mail {align(if modern {left} else {center},block[#super("*") Corresponding author. #link("mailto:"+a.email,a.email)])}
      if rss {for a in au {let extras=(if has(a.at("present_address",default:"")){[Present address: #a.present_address]},if has(a.at("note",default:"")){a.note}).filter(has);if extras.len()>0{block([#a.name. #extras.join([; ])])}}}
      if "front-biography" in slots {v(7pt);slots.at("front-biography")}
    }
    if date-fields.len()>0 {
      let headers=("received_date":"Received","revised_date":"Revised","accepted_date":"Accepted")
      v(5pt);align(if modern {left} else {center},text(size:7.2pt,date-fields.map(f=>headers.at(f)+": "+str(meta.at(f))).join("; ")))
    }
    if contemporary {v(8pt);rule(stroke:(dash:"dotted",paint:gray,thickness:.55pt))}
    if "abstract" in slots {v(if contemporary {8pt} else {17pt});brief([Abstract],slots.abstract)}
    if meta.keywords_list.len()>0 {v(6pt);block(text(size:8pt)[#strong[Keywords:] #(if rss{meta.keywords_list.sorted(key:lower)}else{meta.keywords_list}).join(", ")])}
    if "abbreviations" in slots {block(text(size:8pt)[#strong[Abbreviations:] #slots.abbreviations])}
    for (s,t) in (("lay-summary",[Lay summary]),("abstract-en",[Translated abstract]),("graphical-abstract",[Graphical abstract])) {
      if s in slots {v(if contemporary {14pt} else {12pt});brief(t,slots.at(s))}
    }
    if "key-messages" in slots {if not small {v(11pt)};block(width:100%,stroke:.55pt,inset:7pt,[#strong[Key Messages]#parbreak()#slots.at("key-messages")])}
    if contemporary {v(8pt);rule(stroke:(dash:"dotted",paint:gray,thickness:.55pt))}
    v(if small {if modern {10pt} else {12pt}} else {25pt})
  }
  if rss-part in ("cover-letter","supplement"){
    block(text(size:14pt,weight:"bold",meta.title)); if named and au.len()>0{au.map(x=>x.name).join(", ");parbreak()}
    if rss-part=="cover-letter"{if named{for (k,label) in (("cover-letter",[Covering letter]),("competing-interests",[Conflicts of interest]),("ai-declaration",[AI use disclosure])){if has(s(k)){heading(numbering:none,label);s(k)}}}}else{heading(numbering:none)[Supplementary material];if has(rss-supp){rss-supp};if has(s("bibliography")) or has(s("bib_manual")){heading(numbering:none)[References];render-bib(slots.bibliography,size:sz,leading:4pt,entry-spacing:3pt)}}
    return
  }
  if two {
    context {
      if measure(front,width:bodyw).height>dims.h - dims.top - dims.bottom - 80pt {
        set page(columns:1)
        front
      } else {place(top+left,scope:"parent",float:true,clearance:0pt,block(width:100%,front))}
    }
  } else {front}
  if "epigraph" in slots {block(inset:(left:12pt),text(style:"italic",slots.epigraph))}
  {
    set par.line(numbering:"1",number-align:right,number-margin:left,number-clearance:6pt) if meta.at("line_numbers",default:false)
    slots.body
  }
  let sec(h,k,private:false)={
    if k in slots and (not private or named) {heading(numbering:none,h);slots.at(k)}
  }
  sec([Conflicts of interest],if not named{"competing-interests-blind"}else{"competing-interests"},private:false)
  sec([Funding],"funding",private:true)
  sec([Data availability],if not named{"data-availability-blind"}else{"data-availability"})
  sec([Author contributions statement],"author-contribution",private:true)
  sec([Acknowledgments],"acknowledgements",private:true)
  if rss{
    if has(rss-supp){heading(numbering:none)[Supplementary material];if rss-part=="complete"{rss-supp}else{[Supplementary material is supplied separately.]}}
  }else{sec([Supplementary material],"supplementary-material");sec([Supplementary material],"supplementary")}
  if named and has(s("cover-letter")){
    if rss-part=="complete"{sec([Covering letter],"cover-letter")}else{[The covering letter is supplied separately.]}
  }
  sec([AI use disclosure],if not named{"ai-declaration-blind"}else{"ai-declaration"})
  if slots.bibliography!=none {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:sz,leading:4pt,entry-spacing:3pt)
  }
  sec([Author biography],"biography",private:true)
  if "appendix" in slots {counter(heading).update(0);set heading(numbering:if secnums {"A.1"} else {none});slots.appendix}
  if "landscape" in slots {context {
    let tall=dims.h - dims.top - dims.bottom; let doc=slots.landscape
    if measure(block(width:tall,doc),width:tall).height<=bodyw {
      page(columns:1,align(center+horizon,rotate(-90deg,reflow:true,block(width:tall,doc))))
    } else {page(flipped:true,columns:1,doc)}
  }}
}
