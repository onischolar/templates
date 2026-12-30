#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let g(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ],())
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let mode=g("document_part",d:"main")
  let main=mode in ("main","complete")
  let final=g("stage",d:"initial")=="accepted" and main
  let size=if final{10pt}else{12pt}
  let gap=if final{1.4pt}else{8.7pt}
  let pg=(paper:"a4",margin:if final{(x:44.65pt,top:54pt,bottom:72pt)}else{1in},numbering:"1",number-align:bottom+center)
  set document(title:meta.title,author:au.map(a=>a.name),keywords:meta.keywords_list)
  set page(..pg,columns:if final{2}else{1})
  set columns(gutter:14.2pt)
  set text(font:("Times New Roman",)+latin-serif,size:size,lang:"en",top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:if final{14.4pt}else{0pt},all:true),leading:gap,spacing:if final{7.4pt}else{8.7pt},justify:final)
  set heading(numbering:(..n)=>if n.pos().len()==1{numbering("I.",n.pos().last())}else if n.pos().len()==2{numbering("A.",n.pos().last())}else if n.pos().len()==3{numbering("1)",n.pos().last())}else{numbering("a)",n.pos().last())}) if final
  set heading(numbering:"1.1") if not final
  let ht(h)=context{if h.numbering==none{h.body}else{[#numbering(h.numbering,..counter(heading).at(h.location())) #h.body]}}
  show heading.where(level:1):h=>block(width:100%,above:8pt,below:4pt,sticky:true,{set par(first-line-indent:0pt);if final{align(center,text(size:10pt,weight:"regular",smallcaps(ht(h))))}else{strong(ht(h))}})
  show heading.where(level:2):h=>block(width:100%,above:6pt,below:3pt,sticky:true,{set par(first-line-indent:0pt);emph(ht(h))})
  show heading.where(level:3):set text(size:size,style:"italic",weight:"regular")
  show heading.where(level:4):set text(size:size,weight:"regular",style:"italic")
  set math.equation(numbering:"(1)")
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:table):set figure(supplement:[TABLE],numbering:if final{"I"}else{"1"})
  show figure.where(kind:image):set figure(supplement:[Fig.])
  show figure.caption:set text(size:if final{8pt}else{11pt})
  show figure.caption:set par(first-line-indent:0pt,leading:gap,spacing:gap)
  show table:set text(size:if final{8pt}else{11pt})
  show table.cell:set par(first-line-indent:0pt,leading:gap,spacing:gap)
  set table(align:left+top,inset:3pt)
  show footnote.entry:set text(size:8pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:1.4pt,spacing:3pt)
  show footnote.entry:f=>context {if not query(<export-table-note>).any(m=>m.value.loc==f.note.location()){f}}
  let table-body(body,after:[])=context {
    let start=here()
    counter("export-table-note").update(0)
    {
      show footnote:f=>{
        counter("export-table-note").step()
        context{
          let mark=numbering("a",counter("export-table-note").get().first())
          [#super(mark)#metadata((mark:mark,loc:f.location(),body:f.body))<export-table-note>]
        }
      }
      body
    }
    after
    context {
      for m in query(selector(<export-table-note>).after(start).before(here())){
        block(width:100%,above:4pt,[#super(m.value.mark) #m.value.body])
      }
    }
  }
  show: oni-figures.with(layout:p=>{
    if p.kind==table{
      p.words
      p.captions;v(6pt,weak:true)
      table-body(p.body)
      if p.note!=none{block(width:100%,above:4pt,p.note)}
    }else{oni-figure-layout(p)}
  })
  let section(k,h,allow:true)=if allow and has(s(k)){heading(numbering:none,outlined:false,h);s(k);parbreak()}
  let safe(k)=s(if named{k}else{k+"-blind"})
  let paired(k,h,required:true)=if required or has(safe(k)){heading(numbering:none,outlined:false,h);if has(safe(k)){safe(k)};parbreak()}
  let units(a)=a.at("affiliation_list",default:()).map(u=>if has(u.at("name_en",default:"")){u.name_en}else{u.at("name",default:"")}).filter(has).dedup()
  let person(a)=block(width:100%,align(center,{text(size:if final{11pt}else{12pt},a.name);linebreak();text(size:if final{10pt}else{11pt},style:"italic",units(a).join("; "));for k in ("email","orcid","phone","address","present_address"){if has(a.at(k,default:"")){linebreak();text(size:if final{9pt}else{10pt},if k=="present_address"{[Present address: #a.at(k)]}else{a.at(k)})}};if a.at("corresponding",default:false){linebreak();text(size:9pt,[Corresponding author])}}))
  let front()={
    set par(first-line-indent:0pt,spacing:6pt)
    if has(meta.title){block(width:100%,below:6pt,sticky:true,align(center,text(size:if final{24pt}else{16pt},meta.title)))}
    if au.len()>0{
      if final{for chunk in au.chunks(3){grid(columns:chunk.map(_=>1fr),gutter:10pt,..chunk.map(person))}}else{for a in au{person(a)}}
      if has(g("correspondence_address")){block([*Correspondence:* #g("correspondence_address")])}
      if has(g("fax")){block([*Fax:* #g("fax")])}
    }
    if has(g("running_title")){block([*Running head:* #g("running_title")])}
  }
  let abstract()={
    if has(s("abstract")){block(width:100%,text(size:if final{9pt}else{12pt},weight:if final{"bold"}else{"regular"},[#strong[Abstract]—#s("abstract")]))}
    if meta.keywords_list.len()>0{block(width:100%,text(size:if final{9pt}else{12pt},style:"italic",[#strong[Keywords]—#meta.keywords_list.join(", ")]))}
  }
  let declarations()={
    section("acknowledgements",[Acknowledgment],allow:named)
    if named{heading(numbering:none)[Funding];s("funding");heading(numbering:none)[Authors' Contributions];s("author-contributions")}
    paired("conflicts",[Conflict of Interest])
    paired("data-availability",[Data Availability])
    paired("ethics",[Ethical Statement])
    paired("ai-declaration",[Declaration of AI Usage])
  }
  let cover()={front();section("cover-letter",[Cover Letter],allow:named);section("funding",[Funding],allow:named);paired("conflicts",[Conflict of Interest]);paired("ai-declaration",[Declaration of AI Usage])}
  let refs()=if has(s("bibliography")) or has(s("bib_manual")){
    heading(numbering:none)[References]
    if has(s("bibliography")){render-bib(s("bibliography"),size:if final{8pt}else{12pt},leading:if final{1pt}else{8.7pt},entry-spacing:if final{2.5pt}else{8.7pt})}else{s("bib_manual")}
  }
  if mode=="title-page"{front();abstract();paired("ai-declaration",[Declaration of AI Usage]);return}
  if mode=="cover-letter"{cover();return}
  if mode=="supplement"{front();section("supplement",[Supplementary material]);return}
  if final{
    context{
      if measure(front(),width:506pt).height>650pt{set page(..pg,columns:1);front()}
      else{place(top+left,scope:"parent",float:true,clearance:12pt,block(width:100%,front()))}
    }
  }else{front()}
  abstract()
  let content()={
    s("body");s("figures");s("tables")
    if has(s("appendix")){
      let ap=s("appendix")
      let pieces=ap.at("children",default:(ap,))
      let starts=range(pieces.len()).filter(i=>pieces.at(i).func()==heading and pieces.at(i).depth==1)
      for i in range(calc.max(1,starts.len())){
        let letter=numbering("A",i+1)
        counter(heading).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..n)=>if n.pos().len()==1{letter}else{letter+"."+n.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:8pt,below:4pt,sticky:true,strong([Appendix #letter. #h.body]))
          set figure(numbering:n=>numbering("A.1",i+1,n))
          show figure.where(kind:table):set figure(numbering:n=>numbering("A.1",i+1,n))
          set math.equation(numbering:n=>[(#numbering("A.1",i+1,n))])
          if starts.len()==0{heading(level:1)[Appendix]}
          pieces.slice(if i==0{0}else{starts.at(i)},starts.at(i+1,default:pieces.len())).join()
        }
      }
    }
  }
  let table-capture(x)={
    show figure.where(kind:table):f=>context{
      let p=oni-parts(f)
      let n=if f.numbering==none{none}else{numbering(f.numbering,..f.counter.at(f.location()))}
      let body=if p==none{f.body}else{p.body}
      let title=if p==none{if f.caption==none{none}else{f.caption.body}}else{p.title}
      pdf.artifact([#metadata((n:n,body:body,title:title,note:if p==none{none}else{p.note},footnotes:if p==none{none}else{p.footnotes}))<jmv-table>])
      block(width:100%,[Table #n appears at the end of the manuscript.])
    }
    show table:t=>{pdf.artifact([#metadata((n:none,body:t,title:none,note:none,footnotes:none))<jmv-table>]);block([Table appears at the end of the manuscript.])}
    x
  }
  if final{content()}else{table-capture(content())}
  section("limitations",[Limitations of the Study])
  declarations()
  refs()
  if not final{
    context{
      for m in query(<jmv-table>){
        let x=m.value
        pagebreak(weak:true)
        set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        show table.cell:set par(first-line-indent:0pt,leading:15.6pt,spacing:15.6pt)
        set table(inset:(x:3pt,y:7.8pt),stroke:(_,y)=>if y==0{(top:.5pt,bottom:.5pt)}else{none})
        if x.title!=none{block(width:100%,sticky:true,[Table #x.n. #x.title])}
        table-body(x.body)
        x.note;x.footnotes
      }
    }
  }
  if mode=="complete"{
    if has(s("supplement")){pagebreak(weak:true);set page(..pg,columns:1);section("supplement",[Supplementary material])}
    if named and has(s("cover-letter")){pagebreak(weak:true);set page(..pg,columns:1);cover()}
  }else if has(s("supplement")){block([Supplementary material is supplied separately.])}
}
