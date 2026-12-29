#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta: (:), slots: (:)) = {
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let present(k)=has(s(k))
  let mode=g("document_part",d:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","title","review-copy","cover","biography")
  let people=if named{meta.authors}else{()}
  set document(title:meta.title,author:people.map(a=>a.name))
  set page(paper:"a4",margin:(top:27mm,bottom:25mm,left:25mm,right:25mm),numbering:"1",number-align:bottom+center,header:if mode in ("manuscript","review-copy","title"){align(right,text(size:9pt,style:"italic",[Communications in Transportation Research]))}else{none})
  set text(font:("Times New Roman",)+latin-serif,size:10.5pt,lang:meta.lang_code,top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:.5in,all:true),leading:13.65pt,spacing:13.65pt,justify:false)
  let line-on=g("line_numbers",d:true) and mode in ("manuscript","review-copy")
  set par.line(numbering:n=>text(size:7pt,str(n)),numbering-scope:"document",number-margin:left,number-align:right,number-clearance:10pt) if line-on
  show figure: set par.line(numbering:none) if line-on
  show table: set par.line(numbering:none) if line-on
  show raw: set par.line(numbering:none) if line-on
  show footnote.entry: set par.line(numbering:none) if line-on
  set heading(numbering:"1.1.")
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:2):set text(size:12pt)
  show heading:set block(width:100%,above:20pt,below:13.65pt,sticky:true)
  show heading:set par(first-line-indent:0pt)
  show heading.where(level:1):set align(left)
  show heading.where(level:3):set text(size:10.5pt,style:"italic")
  show heading.where(level:4):set text(style:"italic",weight:"regular")
  show heading.where(numbering:none):set text(size:10.5pt,weight:"bold",style:"normal")
  set figure(gap:6pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set text(size:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure:set block(above:10pt,below:10pt)
  set table(align:left+top,inset:4pt)
  show table:set text(size:9pt,weight:"regular",style:"normal")
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show footnote.entry:set text(size:10pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let title(t:meta.title)=if has(t){block(width:100%,below:13.65pt,sticky:true,align(left,text(size:17pt,weight:"bold",t)))}
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if g("lang") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  let refs()=if present("bibliography") or present("bib_manual"){
    heading(numbering:none)[References]
    if present("bibliography"){render-bib(s("bibliography"),size:10.5pt,leading:13.65pt,entry-spacing:13.65pt,hanging-indent:.5in)}
    else{s("bib_manual")}
  }
  let identity()=if named{
    set par(first-line-indent:0pt)
    let uname(u)=if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}
    let aff(a)=a.at("affiliation_list",default:()).map(uname).filter(has).dedup()
    let units=people.map(aff).flatten().dedup()
    let mark(a)=aff(a).map(u=>numbering("a",units.position(x=>x==u)+1)).join(",")
    if people.len()>0{
      block(width:100%,sticky:true,people.map(a=>[#a.name#if has(mark(a)){super(mark(a))}#if a.at("corresponding",default:false){super("*")}]).join([, ]))
    }
    for (i,u) in units.enumerate(){block([#super(numbering("a",i+1)) #emph(u)])}
    for a in people {
      if a.at("corresponding",default:false){block([#super("*") #emph[Corresponding author:] #a.name])}
      if has(a.at("email",default:"")){block([#emph[E-mail address:] #a.email])}
      if has(a.at("address",default:"")){block(a.address)}
      if has(a.at("phone",default:"")){block([Telephone: #a.phone])}
      if has(a.at("note",default:"")){block(a.note)}
    }
    if present("contact-details"){block(s("contact-details"))}
    if present("present-address"){block(s("present-address"))}
  }
  let appendix()={
    let material=s("appendix")
    if not has(material){return}
    let pieces=if material.has("children"){material.children}else{(material,)}
    let cuts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).at("depth",default:1)==1)
    for i in range(calc.max(1,cuts.len())){
      pagebreak(weak:true)
      let letter=numbering("A",i+1)
      let start=if i==0{0}else{cuts.at(i)}
      let end=if cuts.len()>0{cuts.at(i+1,default:pieces.len())}else{pieces.len()}
      counter(figure.where(kind:table)).update(0)
      counter(figure.where(kind:image)).update(0)
      counter(math.equation).update(0)
      {
        set figure(numbering:n=>numbering("A1",i+1,n))
        set math.equation(numbering:n=>[(#numbering("A1",i+1,n))])
        set heading(supplement:[Appendix],numbering:if cuts.len()<=1{none}else{(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")}})
        show heading.where(level:1):h=>block(width:100%,above:20pt,below:13.65pt,sticky:true,strong([Appendix#if cuts.len()>1{[ #letter]}#if h.body!=[Appendix]{[. #h.body]}]))
        if cuts.len()==0{heading(level:1)[Appendix]}
        pieces.slice(start,end).join()
      }
    }
  }
  let capture(body, source-only:false, tables:false, images:true)={
    show figure.where(kind:image):set figure(alt:"Figure")
    show figure.where(kind:table):set figure(alt:"Table")
    show figure:f=>context{
      if (f.kind==image and images) or (f.kind==table and tables){
        let p=oni-parts(f)
        let n=if f.numbering==none{none}else{numbering(f.numbering,..counter(figure.where(kind:f.kind)).at(f.location()))}
        pdf.artifact([#metadata((kind:f.kind,n:n,body:if p==none{f.body}else{p.body},title:if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title},translated:if p==none{none}else{p.translated},note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes},supplement:f.supplement,alt:f.at("alt",default:none)))<submission-art>])
        if not source-only{
          if f.kind==table{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert Table #n here\]]))}
          else{block(width:100%,above:6pt,below:6pt,align(center,[Fig. #n is supplied as separate artwork.]))}
        }
      }else if not source-only{f}
    }
    if tables or source-only{
      show table:t=>pdf.artifact([
        #if tables{[#metadata((kind:table,n:none,body:t,title:none,translated:none,note:none,footnotes:none,supplement:[Table],alt:none))<submission-art>]}
        #if tables and not source-only{block(width:100%,above:6pt,below:6pt,align(center,[\[Insert table here\]]))}
      ])
      if source-only{
        show text:none
        show raw:none
        show quote:q=>q.body
        show line:none
        show heading:none
        show ref:none
        show math.equation:none
        show footnote:f=>context{pdf.artifact([#metadata(f.location())<submission-source-footnote>])}
        show list:none
        show enum:none
        show parbreak:none
        show pagebreak:none
        pdf.artifact(body)
      }else{body}
    }else{body}
  }
  let deferred(kind, artwork:false)=context{
    let rows=query(<submission-art>).map(m=>m.value).filter(r=>r.kind==kind)
    
    if kind==image and not artwork and rows.len()>0 {pagebreak(weak:true);heading(numbering:none)[Figure legends]}
    for (i,r) in rows.enumerate(){
      if kind==table or (artwork and i>0){pagebreak(weak:true)}
      let caption=if r.n!=none{block(width:100%,above:6pt,below:5pt,sticky:kind==table,[#strong[#r.supplement #r.n.] #if r.title!=none{r.title}])}
      if kind==table{caption;r.body}else if artwork{
        {
          set figure(supplement:r.supplement,numbering:_=>r.n)
          oni-figure(r.body,kind:image,caption:r.title)
        }
      }else{caption}
      if r.translated!=none{block(r.translated)}
      if r.note!=none{block(r.note)}
      if r.footnotes!=none{r.footnotes}
    }
  }
  let conflict-declaration()={
    if present("conflicts"){section("Declaration of competing interests","conflicts")}
    else if g("conflict_status",d:"not-specified")=="none-declared"{heading(numbering:none)[Declaration of competing interests];[The authors declare no competing interests.]}
  }
  let title-fields()={
    title()
    identity()
    if named{
      if people.len()==0{section("Present address","present-address")}
      section("Author note","author-note")
      conflict-declaration()
      section("Funding","funding")
      section("Author contributions (CRediT)","author-contributions")
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Data availability","data-availability")
    }
  }
  let separate(k,en,zh,tw)=if present(k){notice(en,zh,tw)}
  if mode=="title"{title-fields()}
  else if mode in ("figures","legends"){
    set footnote.entry(separator:none)
    show footnote.entry:e=>context{if not query(<submission-source-footnote>).any(m=>m.value==e.note.location()){e}}
    title(t:[Separate artwork])
    capture({s("body");s("figures");s("tables");appendix()},source-only:true)
    deferred(image,artwork:mode=="figures")
    section("Figure legends","figure-legends")
  }
  else if mode=="cover"{title(t:[Cover letter]);title();identity();s("cover-letter")}
  else if mode=="supplement"{
    title(t:[Supplementary material])
    title()
    s("supplement")
    section("Electronic Supplementary Material","supplementary-caption")
    refs()
  }
  else if mode=="biography"{title(t:[Author biography]);if named{s("biography")}}
  else if mode=="highlights"{title(t:[Highlights]);s("highlights")}
  else if mode=="graphical-abstract"{set page(width:13cm,height:5cm,margin:0pt,numbering:none,header:none);show image:set image(width:100%,height:100%,fit:"contain");show figure:f=>f.body;s("graphical-abstract")}
  else{
    title()
    if named{identity()}
    if present("abstract"){
      heading(numbering:none)[Abstract]
      {show parbreak:[ ];s("abstract")}
      parbreak()
    }
    if meta.keywords_list.len()>0{heading(numbering:none)[Keywords];block(meta.keywords_list.join(" · "))}
    if present("nomenclature"){heading(numbering:none)[Nomenclature];{set table(stroke:.5pt);s("nomenclature")};parbreak()}
    let separate-art=mode=="manuscript" and g("figures_placement",d:"inline")=="separate"
    if separate-art{capture({s("body");s("tables");s("figures");appendix()})}
    else{s("body");s("tables");s("figures");appendix()}
    section("Replication and data sharing",if named and present("replication-data"){"replication-data"}else{"replication-data-blind"})
    section("Data availability (anonymized)","anonymous-data-availability")
    if named{
      section("Funding","funding")
      section("Author contributions (CRediT)","author-contributions")
      section("Data availability","data-availability")
      conflict-declaration()
      section("Ethics approval","ethics")
      section("Consent to participate","consent-participate")
      section("Consent for publication","consent-publication")
      section("Author note","author-note")
    }
    section("Declaration of generative AI and AI-assisted technologies in the manuscript preparation process",if not named and present("anonymous-ai-declaration"){"anonymous-ai-declaration"}else if present("ai-declaration"){"ai-declaration"}else{"anonymous-ai-declaration"})
    if named{section("Acknowledgement","acknowledgements")}
    section("Electronic Supplementary Material","supplementary-caption")
    refs()
    if separate-art{deferred(image)}
    section("Figure legends","figure-legends")
    if mode=="review-copy"{
      section("Supplementary material","supplement")
      if named{section("Author biography","biography")}
      section("Highlights","highlights")
      if present("graphical-abstract"){heading(numbering:none)[Graphical abstract];{set figure(numbering:none);s("graphical-abstract")}}
    }else{
      separate("supplement","Electronic supplementary material is submitted separately.","补充材料需单独提交，请选择独立补充材料导出。","補充資料須另交，請選擇獨立補充資料匯出。")
      if named and present("biography"){notice("Author biographies are supplied separately.","作者简介另交。","作者簡介另交。")}
      separate("highlights","Highlights are submitted separately.","研究亮点需另交，请选择研究亮点导出。","研究亮點須另交，請選擇研究亮點匯出。")
      separate("graphical-abstract","The graphical abstract is submitted separately.","图形摘要需另交，请选择图形摘要导出。","圖形摘要須另交，請選擇圖形摘要匯出。")

    }
  }
}
