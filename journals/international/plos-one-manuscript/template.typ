#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta: (:), slots: (:))={
  let export-notice(en, cn, tw) = {
    let lang = meta.at("lang", default: "en")
    if lang in ("zh-TW", "zh-HK", "zh-Hant") { tw }
    else if meta.at("lang_code", default: "en") == "zh" { cn }
    else { en }
  }
  let named=not meta.is_blind
  let mode=meta.at("export_part",default:"complete")
  let sub=meta.at("plos_submission",default:false) and mode!="supporting"
  let authors=if named {meta.authors} else {()}
  let names=authors.map(a=>a.name)
  let places(a)=a.affiliation_list.map(u=>if u.at("name_en",default:"")!=""{u.name_en}else{u.name}).filter(v=>v!="").dedup()
  let affs=authors.map(places).flatten().dedup()
  let dates=meta.at("revision_date",default:"")
  let abr=meta.at("short_title",default:"")
  let cmr=latin-serif.at(4)
  set document(title:meta.title,author:names)
  set page(paper:"us-letter",margin:(left:2.75in,right:.5in,top:.85in,bottom:100.8pt),
    foreground: context pdf.artifact({
      let n=counter(page).get().first(); let last=counter(page).final().first()
      place(top+left,dx:.5in,dy:726.6pt,line(length:7.5in,stroke:2pt))
      place(top+left,dx:.5in,dy:737.5pt,block(width:7.5in,grid(columns:(1fr,1fr),align:(left,right),
        text(font:cmr,size:10pt,dates),text(font:cmr,size:10pt,[#n/#last]),
      )))
    }))
  set text(font:cmr,size:10pt,lang:meta.lang_code,top-edge:.8em,bottom-edge:0pt,hyphenate:true,ligatures:false)
  set par(first-line-indent:.5cm,justify:false,leading:12pt,spacing:12pt)
  set par.line(numbering:if meta.at("line_numbers",default:true) {"1"} else {none},number-margin:right,number-align:left,number-clearance:7pt)
  show par.line: set text(font:cmr,size:9pt)
  show regex("\S{33,}"): t=>t.text.clusters().chunks(7).map(x=>x.join("")).join(sym.zws)
  set heading(numbering:none)
  show heading: set text(weight:"bold",size:12pt)
  show heading: set par(first-line-indent:0pt)
  show heading: set block(above:20pt,below:12pt,sticky:true)
  show heading.where(level:1): set text(size:14.4pt)
  show heading.where(level:2): set block(above:16pt,below:8pt)
  show heading.where(level:3): set block(above:12pt,below:6pt)
  show heading.where(level:4): it=>block(above:8pt,below:3pt,strong(it.body))
  show heading.where(level:5): it=>block(above:8pt,below:3pt,strong(it.body))
  set math.equation(numbering:"(1)",supplement:[Eq])
  show ref: it=>context {
    let e=it.element
    if e!=none and e.func()==math.equation {link(e.location(),[Eq #numbering(e.numbering,..counter(math.equation).at(e.location()))])}
    else if e!=none and e.func()==figure and e.kind==image {link(e.location(),[Fig #counter(figure.where(kind:image)).at(e.location()).first()])}
    else {it}
  }
  show footnote: f=>context [ (#f.body)]
  show footnote.entry: _=>[]
  set footnote.entry(separator:[])
  show figure: set par.line(numbering:none)
  show figure.where(kind:table): set figure.caption(position:top)
  show figure.where(kind:table): it=>context {
    let tw=measure(it.body,width:540pt).width
    if tw>378pt {pad(left:-162pt,it)} else {it}
  }
  // The main manuscript preserves figure legends and notes when original images are uploaded separately.
  show figure.where(kind:image): set figure(supplement:[Fig])
  show figure.where(kind:image): set figure(alt:"Legend for a separately supplied figure; the source image is omitted.") if sub
  show figure.where(kind:image): it=>context {
    let parts=if sub {oni-parts(it)} else {none}
    if parts==none {
      if sub and it.caption!=none {it.caption} else {it}
    } else {
      block(width:100%,above:8pt,below:8pt,sticky:parts.body.func()==grid or parts.translated!=none or parts.note!=none,align(left,{
        if parts.number!=none {strong(parts.number);[. ]}
        if parts.title!=none {parts.title} else {[Image supplied separately.]}
      }))
      if parts.body.func()==grid {
        show image:none
        show figure.where(kind:"oni-subfigure"): set figure(alt:"Legend for a separately supplied panel; the source image is omitted.")
        parts.body
      }
      if parts.translated!=none {block(width:100%,above:.35em,sticky:parts.note!=none,align(left,parts.translated))}
      if parts.note!=none {block(width:100%,above:.35em,align(left,parts.note))}
      parts.footnotes
    }
  }
  set figure.caption(separator:[. ])
  show figure.caption: it=>context {
    set par(first-line-indent:0pt,justify:false,leading:4pt)
    let prefix=if it.numbering==none {[]} else {
      strong([#if it.kind==image {[Fig]} else {it.supplement} #it.counter.display(it.numbering). ])
    }
    block(width:100%,sticky:it.kind==table,align(left,[#prefix#it.body]))
  }
  set table(inset:(x:4pt,y:3pt),stroke:.4pt)
  show table: set text(size:9pt)
  show table: set par(first-line-indent:0pt,leading:3pt)
  show table: it=>align(center,block(breakable:true,it))
  show raw: set text(font:mono-stack,size:9pt)
  show raw.where(block:true): oni-raw-block
  let part(lbl,key,allow:true)={
    if allow and key in slots {
      let content=slots.at(key)
      let nodes=content.fields().at("children",default:(content,))
      if not nodes.any(n => n.func()==heading and n.fields().at("level",default:1)==1) {
        heading(numbering:none,lbl)
      }
      content
    }
  }
  if mode=="supporting" {
    block(text(size:14.4pt,weight:"bold",meta.title))
    part([Supporting information],"supporting-information")
    if "appendix" in slots {slots.appendix}
    if slots.bibliography!=none and slots.bibliography!=[] {
      heading(numbering:none)[References]
      render-bib(slots.bibliography,size:10pt,leading:12pt,entry-spacing:5pt)
    }
  } else {
  {
    set par(first-line-indent:0pt,leading:5pt,spacing:9pt)
    set par.line(numbering:none)
    v(35.2pt)
    block(sticky:names.len()>0,text(size:14.4pt,weight:"bold",meta.title))
    if abr!="" {block(text(size:10pt,[Short title: #abr]))}
    if named and names.len()>0 {
      let equal=authors.filter(a=>a.at("equal_contribution",default:false))
      let moved=authors.filter(a=>a.at("present_address",default:"")!="")
      let dead=authors.filter(a=>a.at("deceased",default:false))
      let corr=authors.filter(a=>a.at("corresponding",default:false))
      let consortium=meta.at("consortium",default:"")
      block(text(weight:"bold",authors.map(a=>{
        let ali=places(a).map(b=>str(affs.position(q=>q==b)+1)).join(",")
        let mark=[#ali#if a in equal {[¶]}#if a in moved {[¤]}#if a in dead {[†]}#if a in corr {[\*]}]
        [#a.name#super(mark)]
      }).join(", ",last:", ")+if consortium=="" {[]} else {[ with #consortium#super("§")]}))
      for (i,a) in affs.enumerate() {block([#strong(str(i+1)) #a])}
      if equal.len()>0 {block([¶ #equal.map(a=>a.name).join(", "): Equal contribution.])}
      for a in moved {block([¤ #a.name: #a.present_address])}
      for a in dead {block([† #a.name: Deceased.])}
      if slots.at("consortium-note",default:none) not in (none,[],[ ],"") {block(if consortium!=""{[§ #slots.at("consortium-note")]}else{[Consortium note: #slots.at("consortium-note")]})}
      for a in corr {
        let e=a.at("email",default:"")
        block([\* #a.name#if e!="" {[ (#link("mailto:"+e,e))]}])
      }
      if "author-note" in slots {block(slots.at("author-note"))}
    }
    if "abstract" in slots {
      heading(numbering:none)[Abstract]
      block({set par(leading:12pt,spacing:12pt); slots.abstract})
    }
    if "author-summary" in slots {
      heading(numbering:none)[Author summary]
      block({set par(leading:12pt,spacing:12pt); slots.at("author-summary")})
    }
  }
  slots.body
  part([Acknowledgments],"acknowledgements",allow:named)
  part([AI disclosure],"ai-declaration")
  if slots.bibliography!=none and slots.bibliography!=[] {
    heading(numbering:none)[References]
    render-bib(slots.bibliography,size:10pt,leading:12pt,entry-spacing:5pt)
  }
  part([Supporting information captions],"supporting-information-captions")
  if mode == "main" {
    if slots.at("appendix", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Appendix: Submit this separately. Select “Supporting information” under Export file to create it.", "附录需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "附錄須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
    if slots.at("supporting-information", default: none) not in (none, [], [ ], "") {
      block(width: 100%, above: 6pt, below: 6pt, text(style: "italic", export-notice("Supporting information: Submit this separately. Select “Supporting information” under Export file to create it.", "支持材料需另交。请在“导出文件”中选择“独立补充材料”生成文件。", "支援材料須另行提交。請在「匯出檔案」中選擇「獨立補充材料」產生檔案。")))
    }
  }
  if mode=="complete" {
    part([Supporting information],"supporting-information")
    if "appendix" in slots {slots.appendix}
  }
  }
}
