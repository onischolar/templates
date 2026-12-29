#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show:oni-academic-defaults
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,[],[ ],"")
  let present(k)=has(s(k))
  let mode=meta.at("document_part",default:"manuscript")
  let named=not meta.is_blind and mode in ("manuscript","accepted","cover")
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"us-letter",margin:1in,numbering:none)
  set text(font:("Times New Roman",)+latin-serif,size:12pt,top-edge:1em,bottom-edge:0pt,lang:meta.lang_code)
  set par(first-line-indent:(amount:.5in,all:true),leading:15.6pt,spacing:15.6pt,justify:false)
  set heading(numbering:none)
  show heading:set text(size:12pt,weight:"bold")
  show heading.where(level:1).or(heading.where(level:2),heading.where(level:4),heading.where(level:5),heading.where(level:6),heading.where(level:7),heading.where(level:8),heading.where(level:9)):set par(first-line-indent:0pt,leading:8.7pt)
  show heading:set block(width:100%,sticky:true,above:18pt,below:8.7pt)
  show heading.where(level:1):h=>block(width:100%,above:18pt,below:8.7pt,sticky:true,align(center,strong(upper(h.body))))
  show heading.where(level:2):set align(left)
  show heading.where(level:3):h=>text(weight:"regular",style:"italic")[#h.body. ]
  show heading.where(level:4):h=>strong(emph([#h.body. ]))
  show heading.where(level:5):h=>strong(emph([#h.body. ]))
  show heading.where(level:6):h=>strong(emph([#h.body. ]))
  set figure(gap:7pt)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show figure.caption:set block(width:100%,sticky:true)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  show:oni-figures
  set math.equation(numbering:"(1)")
  show raw.where(block:true):oni-raw-block
  let endcounter=counter("amp-endnote")
  set footnote.entry(separator:none,clearance:0pt,gap:0pt,indent:0pt)
  show footnote.entry:_=>[]
  show footnote:n=>context{
    endcounter.step()
    context{
      let k=endcounter.get().first()
      [#metadata((index:k,body:n.body))<amp-endnote>#link(label("amp-note-"+str(k)),super(str(k)))]
    }
  }
  let notes()=context{
    let ns=query(<amp-endnote>).map(it=>it.value)
    if ns.len()>0 or present("bib_manual") or present("notes"){
      heading(numbering:none)[Endnotes]
      for n in ns{
        block(width:100%,[#metadata(none)#label("amp-note-"+str(n.index))#super(str(n.index)) #n.body])
      }
      if present("notes"){s("notes")}
      if present("bib_manual"){
        block(text(style:"italic")[Manually entered references: incorporate these into the numbered endnotes before submission.])
        s("bib_manual")
      }
    }
    if ns.len()==0 and not present("bib_manual") and present("bibliography"){
      heading(numbering:none)[Manually entered references]
      [Incorporate these references into the numbered endnotes before submission.]
      render-bib(s("bibliography"),size:12pt,leading:15.6pt,entry-spacing:15.6pt)
    }
  }
  let title(t:meta.title)=if has(t){block(width:100%,below:15.6pt,sticky:true,align(center,strong(t)))}
  let section(t,k)=if present(k){heading(numbering:none,t);s(k);parbreak()}
  let identity()={
    for a in authors{
      block(strong(a.name))
      for field in (a.affiliation_list.map(u=>u.at("name",default:"")).filter(has).join("; "),a.at("address",default:""),a.at("phone",default:""),a.at("email",default:"")){
        if has(field){block(field)}
      }
    }
    section("Acknowledgments","acknowledgements")
    section("Funding","funding")
    section("Author note","author-note")
    section("AI use disclosure","ai-declaration")
  }
  let notice(en,zh,tw)=block(width:100%,above:6pt,below:6pt,text(style:"italic",if meta.at("lang",default:"") in ("zh-TW","zh-HK","zh-Hant"){tw}else if meta.lang_code=="zh"{zh}else{en}))
  if mode=="cover"{title();if named{identity();section("Cover letter","cover-letter")};return}
  if mode in ("manuscript","accepted") and named{
    title();identity();if present("abstract") or present("body"){pagebreak(weak:true)}
  }
  if mode=="supplement"{
    title(t:[Additional Materials]);title()
    oni-run-in-headings(s("supplement"),levels:(3,))
    if present("appendix"){
      let body=s("appendix")
      let nodes=body.at("children",default:(body,))
      let cuts=range(nodes.len()).filter(i=>nodes.at(i).func()==heading and nodes.at(i).at("depth",default:1)==1)
      for i in range(calc.max(1,cuts.len())){
        let letter=numbering("A",i+1)
        let from=if i==0{0}else{cuts.at(i)}
        let to=if cuts.len()>0{cuts.at(i+1,default:nodes.len())}else{nodes.len()}
        counter(heading).update(0)
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        {
          set heading(supplement:[Appendix],numbering:(..ns)=>if ns.pos().len()==1{letter}else{letter+"."+ns.pos().slice(1).map(str).join(".")})
          show heading.where(level:1):h=>block(width:100%,above:18pt,below:8.7pt,sticky:true,strong([Appendix #letter#if h.body!=[Appendix]{[: #h.body]}]))
          set figure(numbering:n=>letter+str(n))
          set math.equation(numbering:n=>[(#letter#n)])
          if cuts.len()==0{heading(level:1)[Appendix]}
          oni-run-in-headings(nodes.slice(from,to).join(),levels:(3,))
        }
      }
    }
    notes()
    return
  }
  title()
  if present("abstract"){s("abstract");parbreak()}
  if meta.keywords_list.len()>0{block([Keywords: #meta.keywords_list.join("; ")])}
  if present("body"){pagebreak(weak:true);oni-run-in-headings(s("body"),levels:(3,))}
  notes()
  if present("supplement") or present("appendix"){
    notice("Additional materials and appendices are submitted separately.","附录及补充材料另行提交。","附錄及補充資料另行提交。")
  }
}
