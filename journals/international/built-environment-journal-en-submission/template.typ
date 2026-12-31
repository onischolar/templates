
#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default
#let oni-template(meta: (:), slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_declaration: meta.at("ai_declaration_blind", default: "")) } else { meta }
  show: oni-academic-defaults
  let get(d,k)={let v=d.at(k,default:"");if v==none {""} else {v}}
  let face=(..latin-serif,..zh-serif).dedup()
  let named=not meta.is_blind
  let au=if named {meta.authors} else {()}
  let only=named and get(meta,"cover_only")==true
  let full="abstract" in slots
  let units(a)=a.at("affiliation_list",default:()).filter(u=>u.name!="")
  let ul=au.map(units).flatten()
  let uk=ul.map(u=>u.name).dedup()
  let name-at(k)={let e=ul.find(u=>u.name==k and get(u,"name_en")!="");if e==none {k} else {e.name_en}}
  let has-mail(a)=a.at("corresponding",default:false) and get(a,"email")!=""
  let soft(s)=s.replace(regex("[.@_-]"),m=>m.text+"\u{200b}")
  let hmark()=block(width:100%,height:145pt,{
    let at(x,y,c)=place(top+left,dx:x - 59.55pt,dy:y,c)
    at(81.2pt,77.60pt,image("/__tpl__/bej-mark.jpeg",width:48.85pt))
    at(226.55pt,73.10pt,image("/__tpl__/uitm-press-mark.png",width:78.8pt))
    at(82.3pt,117.25pt,text(size:6pt,[e-ISSN: 2637-0395]))
    at(238.6pt,96.95pt,text(size:7pt,[Available online at]))
    at(206.1pt,104.95pt,text(size:7pt,"journal.uitm.edu.my/index.php/BEJ"))
    at(378.5pt,70.05pt,line(length:95.6pt,stroke:1.5pt))
    at(378.5pt,137.05pt,line(length:95.6pt,stroke:1.5pt))
    at(378.5pt,90.73pt,block(width:95.6pt,align(center,box(text(font:latin-sans,size:11pt,weight:"bold",[Built Environment])))))
    at(378.5pt,105.53pt,block(width:95.6pt,align(center,text(font:latin-sans,size:11pt,weight:"bold",[Journal]))))
  })
  let mast(first)=context {
    if counter(page).get().first()==first {align(top+left,hmark())}
    else {move(dy:2.9pt,align(center,text(size:8pt,style:"italic",[Built Environment Journal])))}
  }
  set document(title:meta.title,author:au.map(a=>a.name))
  set text(font:face,size:10pt,lang:"en",region:"GB",hyphenate:false,top-edge:9.35pt,bottom-edge:0pt)
  set par(leading:3.9pt,spacing:9.9pt,justify:true,first-line-indent:17pt)
  show link: set text(fill:black)
  let letter(n)=numbering("a",n)
  set footnote(numbering:letter)
  set footnote.entry(separator:line(length:70pt,stroke:.35pt),gap:2pt,clearance:6pt,indent:0pt)
  show footnote.entry: set text(size:8pt,top-edge:7.4pt)
  show footnote.entry: set par(leading:1.8pt,spacing:1.8pt,first-line-indent:0pt)
  show footnote.entry: set par.line(numbering:none)
  let center-text(c,sz,edge,below:0pt)=block(width:100%,below:below,align(center,{
    set par(justify:false,first-line-indent:0pt,leading:2.15pt,spacing:2.15pt)
    text(size:sz,top-edge:edge,c)
  }))
  let title()=center-text({set par(leading:16.8pt);meta.title},17pt,15.8pt,below:12pt)
  let desc(c)=block(width:100%,{set par(first-line-indent:0pt);c})
  let htext(c,lev:1,mark:none)=block(width:100%,above:if lev==1 {18pt} else {12pt},below:if lev==1 {12pt} else if lev==2 {6pt} else {3pt},sticky:true,align(left,{
    set par(leading:2.65pt,spacing:2.65pt,first-line-indent:0pt,justify:false)
    let weight=if lev<=2 {"bold"} else {"regular"}
    let tt=text(size:10pt,weight:weight,style:if lev==3 {"italic"} else {"normal"},if lev==1 {upper(c)} else if lev==3 {lower(c)} else {c})
    if mark==none {tt} else {grid(columns:(21.3pt,1fr),text(size:10pt,top-edge:9.35pt,weight:weight,mark),tt)}
  }))
  let omit-head(h)={let p=lower(h.body.fields().at("text",default:""));p in ("appendix","references")}
  let hl=counter("bej-head")
  let ap=counter("bej-app-heading")
  show heading.where(level:4): set heading(numbering:none,outlined:false,bookmarked:false)
  show heading.where(level:5): set heading(numbering:none,outlined:false,bookmarked:false)
  show heading.where(level:6): set heading(numbering:none,outlined:false,bookmarked:false)
  show ref: r=>if r.element!=none and r.element.func()==heading {link(r.target,r.element.body)}
  else if r.element!=none and r.element.func()==math.equation {context {
    let i=counter(math.equation).at(r.element.location()).first()
    link(r.target,[(#i)])
  }} else {r}
  set math.equation(numbering:"(1)",number-align:right)
  show math.equation.where(block:true): set block(above:12pt,below:12pt)
  set figure(numbering:"1",placement:none,gap:10pt)
  show figure.where(kind:image): set figure(supplement:[Fig.])
  show figure.where(kind:table): set figure(supplement:[Table])
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.caption: cap=>block(sticky:cap.kind == table,width:100%,align(left,{
    let tb=cap.kind==table
    set text(size:if tb {8pt} else {9pt},top-edge:if tb {7.4pt} else {8.4pt},weight:if tb {"bold"} else {"regular"})
    set par(first-line-indent:0pt,leading:2pt,spacing:2pt,justify:false)
    set par.line(numbering:none)
    if cap.numbering!=none [#cap.supplement #context cap.counter.display(cap.numbering). ]
    cap.body
  }))

  set list(marker:range(1,16).map(i=>[(#numbering("i",i))]),indent:34.8pt,body-indent:9pt)
  set table(stroke:(_,y)=>(top:if y==0{.5pt},bottom:if y==0{.5pt}),inset:(x:4pt,y:2.5pt))
  show table: set text(size:8pt,top-edge:7.4pt)
  show table: set par(leading:2pt,spacing:2pt,first-line-indent:0pt)
  show table: set par.line(numbering:none)
  show table: t=>{
    if t.children.any(c=>c.func()==table.hline or c.func()==table.vline){t}
    else {block(width:auto,breakable:true,stroke:(bottom:.5pt),t)}
  }
  let ruled(it)={
    let cs=it.children
    let n=it.columns.len()
    let rules=cs.any(c=>c.func()==table.hline or c.func()==table.vline)
    let has-header=cs.any(c=>c.func()==table.header)
    let simple=cs.all(c=>c.func()==table.cell and c.fields().at("colspan",default:1)==1 and c.fields().at("rowspan",default:1)==1)
    if rules or n==0 {it}
    else {
      let a=it.fields()
      let _=a.remove("children")
      if has-header {let _=a.insert("stroke",(_,y)=>(bottom:if y==0{.5pt}));table(..a,table.hline(y:0,stroke:.5pt),..cs,table.hline(stroke:.5pt))}
      else if simple and cs.len()>=n {let _=a.insert("stroke",(_,y)=>(bottom:if y==0{.5pt}));table(..a,table.hline(y:0,stroke:.5pt),table.header(..cs.slice(0,n)),..cs.slice(n),table.hline(stroke:.5pt))}
      else {let _=a.insert("stroke",none);table(..a,table.hline(y:0,stroke:.5pt),..cs,table.hline(stroke:.5pt))}
    }
  }
  show figure.where(kind:table): f=>{
    show figure.caption: cap=>block(sticky:true,breakable:false,cap)
    let parts=oni-parts(f)
    parts.captions
    v(figure.gap,weak:true)
    align(center,ruled(parts.body))
    parts.note
    parts.footnotes
  }
  if named and (only or au.len()>0 or ("acknowledgements" in slots) or ("author_biographies","funding","coi","contributions","ethics").any(k=>get(meta,k)!="")) {
    set page(width:544.3pt,height:742.7pt,margin:(left:59.55pt,right:59.55pt,top:74pt,bottom:70.9pt),header-ascent:18pt,header:mast(1),footer:none,numbering:none)
    v(136.7pt)
    title()
    if au.len()>0 {
      let byline=au.map(a=>{
        let ids=units(a).map(u=>str(uk.position(k=>k==u.name)+1)).dedup()
        if a.at("corresponding",default:false) {ids.push("*")}
        [#a.name#if ids.len()>0 {super(ids.join(","))}]
      })
      v(16.9pt)
      center-text(byline.join([, ]),13pt,12.1pt,below:15.8pt)
      for (i,k) in uk.enumerate() {center-text(emph([#super(str(i+1))#name-at(k)]),8pt,7.4pt,below:2pt)}
      if au.any(has-mail) {
        let m=au.filter(has-mail).map(a=>{let e=get(a,"email");link("mailto:"+e,soft(e))})
        place(bottom+left,float:true,scope:"parent",clearance:8pt,block(width:100%,{
          line(length:70pt,stroke:.4pt)
          set text(size:8pt,top-edge:7.4pt)
          set par(justify:false,first-line-indent:0pt,leading:2pt,spacing:2pt)
          [\*Corresponding author. E-mail address: #m.join([; ])]
        }))
      }
    }
    htext([Author information],mark:[1.])
    desc(strong[About the Authors])
    if get(meta,"author_biographies")!="" {
      for s in get(meta,"author_biographies").split("\n").filter(s=>s!="") {desc(s)}
    }
    for (i,k) in ("funding","coi","contributions","ethics").enumerate() {
      htext(([Acknowledgements/Funding],[Conflict of interest statement],[Authors’ contributions],[Ethics statement]).at(i),mark:[#(i+2).])
      if k=="funding" and "acknowledgements" in slots {slots.acknowledgements}
      if get(meta,k)!="" {desc(get(meta,k))}
    }
    if not only {pagebreak(weak:true)}
  }
  if not only {
    context {
      let first=counter(page).get().first()
      set page(width:544.3pt,height:742.7pt,margin:(left:59.55pt,right:59.55pt,top:74pt,bottom:70.9pt),header-ascent:18pt,header:mast(first),footer:none,numbering:none)
      set par.line(numbering:if meta.at("line_numbers",default:true) {n=>text(font:latin-serif,size:10pt,str(n))} else {none},numbering-scope:"document",number-margin:left,number-clearance:13.5pt)
      show heading: h=>{
        if h.level>3 {desc(emph(h.body))}
        else {
          let free=h.level==1 and omit-head(h)
          if not free {hl.step(level:h.level)}
          htext(h.body,lev:h.level,mark:if free {none} else {context hl.display(if h.level==1 {"1."} else {"1.1"})})
        }
      }
      v(94.7pt)
      title()
      if full or meta.keywords_list.len()>0 {
        block(width:100%,above:94.5pt,below:14pt,{
          set par.line(numbering:none)
          set par(first-line-indent:0pt,leading:1.15pt,spacing:1.15pt,justify:false)
          grid(columns:(5.7pt,143.7pt,13pt,1fr,5.7pt),align:top, [],
            block(width:100%,{
              text(size:10pt,[ARTICLE INFO])
              line(length:100%,stroke:.5pt)
              if meta.keywords_list.len()>0 {
                text(size:9pt,emph[Keywords:])
                for k in meta.keywords_list {block(text(size:9pt,k))}
              }
            }),[],
            if full {block(width:100%,{
              text(size:10pt,[ABSTRACT])
              line(length:100%,stroke:.5pt)
              set text(size:9pt,top-edge:8.4pt)
              set par(justify:true)
              slots.abstract
            })} else {[]},[])
          line(length:100%,stroke:.5pt)
        })
      }
      if "body" in slots {slots.body}
      if full or get(meta,"ai_declaration")!="" or get(meta,"data_availability")!="" {
        hl.step()
        htext([Declaration of generative AI in the writing process],mark:context hl.display("1."))
        if get(meta,"ai_declaration")!="" {desc(get(meta,"ai_declaration"))}
        hl.step()
        htext([Data availability/supplementary materials],mark:context hl.display("1."))
        if get(meta,"data_availability")!="" {desc(get(meta,"data_availability"))}
      }
      if slots.bib_entries.len()>0 or slots.at("bibliography",default:none) not in (none,[]) {
        hl.step()
        htext([References],mark:context hl.display("1."))
        {
          set text(size:9pt,top-edge:8.4pt)
          slots.at("bib_manual", default: none)
          oni-bib-default(mode:"hanging",entries:slots.bib_entries,leading:2.6pt,entry-spacing:11.6pt,hanging-indent:17.85pt)
        }
      }
      if "appendix" in slots {
        show heading: h=>{
          if h.level>3 {desc(emph(h.body))}
          else {
            ap.step(level:h.level)
            htext(h.body,lev:h.level,mark:context ap.display(if h.level==1 {"A."} else if h.level==2 {"A1."} else {"A1.1"}))
          }
        }
        slots.appendix
      }
    }
  }
}
