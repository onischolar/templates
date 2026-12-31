#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let mode=meta.at("export_mode",default:"review")
  let named=not meta.is_blind and mode in ("review","final","complete","artwork")
  let full=meta.at("paper_kind",default:"full")=="full"
  let a=if named {meta.authors}else{()}
  let aff(x)=x.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.name}).filter(has).dedup()
  let units=a.map(aff).flatten().dedup()
  let mark(x)=aff(x).map(u=>str(units.position(v=>v==u)+1)).join(",")
  let label-text(c)=if meta.at("lang",default:"") in ("zh-TW","zh-HK","zh-Hant") {c.at(2)} else if meta.lang_code=="zh" {c.at(1)} else {c.first()}
  set document(title:meta.title,author:a.map(x=>x.name))
  set page(paper:"us-letter",columns:if mode=="artwork"{1}else{2},margin:(top:1in,bottom:.5in,x:.5in),numbering:none,header:none,footer:none)
  set columns(gutter:.5in)
  set text(font:("Times New Roman",)+latin-serif,size:11pt,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.25in,all:true),leading:2.6pt,spacing:2.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:11pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2)):set par(first-line-indent:0pt)
  show heading.where(level:1):h=>block(width:100%,above:13.6pt,below:13.6pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):h=>block(width:100%,above:13.6pt,below:13.6pt,sticky:true,strong(h.body))
  show heading.where(level:3).or(heading.where(level:4)).or(heading.where(level:5)):it=>[#text(size:11pt,weight:"regular",style:"italic")[#it.body.]#h(.3em)]
  set math.equation(numbering:"(1)",number-align:right)
  set figure(gap:6pt)
  show figure.where(kind:image):set figure(supplement:[Figure],numbering:"1")
  show figure.where(kind:table):set figure(supplement:[Table],numbering:"1")
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:[. ])
  show figure.caption:set text(size:10pt)
  show figure.caption:set par(first-line-indent:0pt,leading:2.6pt,spacing:3pt)
  show figure.caption.where(position:top):set block(sticky:true,below:4pt)
  set table(inset:(x:3pt,y:2pt),align:left+top)
  show table.cell:set text(size:10pt)
  show table.cell:set par(first-line-indent:0pt,leading:2pt,spacing:2pt)
  set footnote.entry(separator:none)
  show footnote.entry:_=>[]
  // HFES forbids footnotes, so the supplied note is incorporated in the paragraph without loss.
  show footnote:f=>[(#f.body)]
  let front()={
    set par(first-line-indent:0pt,leading:2.6pt,spacing:3pt,justify:false)
    if has(meta.title){block(width:100%,below:11pt,align(center,strong(meta.title)))}
    if a.len()>0 {
      block(width:100%,above:4pt,below:6pt,align(center,emph(a.map(x=>[#x.name#if mark(x)!=""{super(mark(x))}]).join([, ]))))
    }
    if units.len()>0 {
      block(width:100%,below:10pt,align(center,emph({
        for (i,u) in units.enumerate(){[#super(str(i+1))#u];linebreak()}
        let contacts=a.filter(x=>has(x.at("email",default:"")))
        if contacts.len()>0{contacts.map(x=>x.email).join(", ")}
      })))
    }
    if full and has(s("abstract")){block(width:100%,inset:(x:7pt),above:6pt,below:9pt,s("abstract"))}
    if meta.keywords_list.len()>0{block(width:100%,above:3pt,below:6pt,[*Keywords:* #meta.keywords_list.join(", ")])}
  }
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:10pt,leading:2.6pt,entry-spacing:2.6pt,hanging-indent:.25in)}
    else{s("bib_manual")}
  }
  let num(f)=counter(figure.where(kind:f.kind)).at(f.location()).first()
  let record(f,visible:false)=context {
    let p=oni-parts(f)
    if p==none{return f}
    let n=num(f)
    let lab=if f.numbering==none{[]}else{[#f.supplement #numbering(f.numbering,n)]}
    pdf.artifact([#metadata((kind:f.kind,body:p.body,title:p.title,label:lab,note:p.note,translated:p.translated,notes:p.footnotes))<hfes-art>])
    if visible {
      pdf.artifact(block(width:100%,above:7pt,below:7pt,align(center,[#text(style:"italic",[\[#label-text(("Insert","插入","插入")) #lab #label-text(("here","于此","於此"))\]])])))
      if p.title!=none{block(width:100%,above:3pt,[#lab. #p.title])}
      if p.translated!=none{p.translated}
      if p.note!=none{p.note}
    }
  }
  let raw-table(t,visible:false)=pdf.artifact([
    #metadata((kind:table,body:t,title:none,label:[],note:none,translated:none,notes:none))<hfes-art>
    #if visible{block(width:100%,above:7pt,below:7pt,align(center,text(style:"italic",label-text(("[Insert unnumbered table here]","[在此插入无题名表格]","[在此插入無題名表格]")))))}
  ])
  let manuscript-content()={
    if not full and has(s("abstract")){s("abstract");parbreak()}
    oni-run-in-headings(s("body"),levels:(3,4,5))
    if has(s("tables")){s("tables")}
    if has(s("figures")){s("figures")}
    if has(s("appendix")){
      counter(heading).update(0)
      set heading(numbering:"A.1",supplement:[Appendix])
      show heading.where(level:1):hdr=>context block(width:100%,above:13.6pt,below:13.6pt,sticky:true,align(center,strong([APPENDIX #numbering("A",counter(heading).at(hdr.location()).first()). #upper(hdr.body)])))
      show heading.where(level:2):hdr=>context block(width:100%,above:13.6pt,below:13.6pt,sticky:true,strong([#numbering(hdr.numbering,..counter(heading).at(hdr.location())) #hdr.body]))
      oni-run-in-headings(s("appendix"),levels:(3,4,5))
    }
  }
  if mode=="artwork" {
    set par(first-line-indent:0pt)
    if has(meta.title){block(width:100%,below:10pt,strong(meta.title))}
    pdf.artifact({
      show text:_=>[]
      show raw:_=>[]
      show quote:_=>[]
      show line:_=>[]
      show heading:_=>[]
      show math.equation:_=>[]
      show footnote:_=>[]
      show list:_=>[]
      show enum:_=>[]
      show ref:_=>[]
      show figure.where(kind:image):f=>record(f)
      show figure.where(kind:table):f=>record(f)
      show table:t=>raw-table(t)
      manuscript-content()
    })
    context {
      for (i,x) in query(<hfes-art>).map(m=>m.value).enumerate(){
        if i>0{pagebreak(weak:true)}
        let cap()=if x.title!=none{block(width:100%,below:6pt,sticky:x.kind==table,[#strong(x.label). #x.title])}
        if x.kind==table {cap()}
        x.body
        if x.kind==image {v(6pt);cap()}
        if x.translated!=none{x.translated}
        if x.note!=none{x.note}
        if x.notes!=none{x.notes}
      }
    }
  }else{
    place(top,scope:"parent",float:true,front())
    if mode=="final"{
      show figure.where(kind:image):f=>record(f,visible:true)
      show figure.where(kind:table):f=>record(f,visible:true)
      show table:t=>raw-table(t,visible:true)
      manuscript-content()
    }else{manuscript-content()}
    if named and has(s("acknowledgements")){heading[Acknowledgments];s("acknowledgements")}
    let conflicts=if named and not has(s("conflicts")) and meta.at("conflict_status",default:"unspecified")=="none" {[The authors declare no conflicting interests.]}else{s(if named{"conflicts"}else{"anonymous-conflicts"})}
    let funding=if named and not has(s("funding")) and meta.at("funding_status",default:"unspecified")=="none" {[The authors received no financial support for this research.]}else{s(if named{"funding"}else{"anonymous-funding"})}
    if named or has(conflicts){heading[Declaration of Conflicting Interests];if has(conflicts){conflicts}}
    if named or has(funding){heading[Funding];if has(funding){funding}}
    if has(s("ai-disclosure")){heading[AI Use Disclosure];s("ai-disclosure")}
    refs()
  }
}
