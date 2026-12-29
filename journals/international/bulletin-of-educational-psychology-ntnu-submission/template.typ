#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let english=meta.lang_code.starts-with("en")
  let main-font=if english{latin-serif}else{zh-serif}
  let continuation=if english{[(continued)]}else{[（續）]}
  show: oni-academic-defaults.with(quote-inset:if english{(left:2em)}else{(x:2em)},continued:(i,last)=>if i>0{block(width:100%,{align(left,continuation);v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  let people=if meta.at("is_blind",default:false){()}else{meta.at("authors",default:())}
  set document(title:meta.title,author:people.map(a=>a.at("name",default:"")))
  set page(paper:"a4",margin:(top:25.4mm,bottom:25.4mm,left:31.7mm,right:31.7mm),numbering:"1",number-align:bottom+center)
  set text(font:main-font,lang:if english{"en"}else{"zh"},region:if english{"US"}else{"TW"},size:12pt,top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:3pt,spacing:3pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  let note-target(n)=label("bep-endnote-"+str(n))
  show footnote:f=>context {
    let n=counter(footnote).at(f.location()).first()
    super(link(note-target(n),str(n)))
  }
  let row(body,face:main-font,size:12pt,pos:left,weight:"regular",above:6pt,below:6pt,sticky:false)=if has(body){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face) if face!=none
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:3pt,spacing:3pt,justify:pos==left)
      align(pos,body)
    })
  }
  let title-page(title,abstract,keys,en:false,show-people:false)={
    let face=if en{latin-serif}else{if english{none}else{zh-serif}}
    if has(title){row(title,face:face,size:if en{18pt}else{20pt},weight:"bold",pos:center,above:0pt,below:6pt,sticky:true)}
    if show-people and people.len()>0{
      for a in people{
        let orgs=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has)
        if orgs.len()==0 and has(a.at("affiliation",default:"")){orgs=(a.affiliation,)}
        row(a.at("name",default:""),face:face,pos:center,above:3pt,below:3pt,sticky:true)
        if orgs.len()>0{row(orgs.join([；]),face:face,pos:center,size:11pt,above:0pt,below:6pt)}
      }
    }
    if show-people and not meta.at("is_blind",default:false) and has(s("acknowledgements")){
      row([#strong(if en{[Acknowledgments: ]}else{[致謝：]})#s("acknowledgements")],face:face)
    }
    if has(abstract){
      row(abstract,face:face)
    }
    if has(keys){
      row([#text(weight:"bold")[#if en{[Keywords: ]}else{[關鍵詞：]}]#keys],face:face,above:12pt)
    }
  }
  let main-keys=meta.keywords_list
  let paired-zh=m("chinese_keywords")
  if english{title-page(meta.title,s("abstract"),main-keys.join(", "),en:true,show-people:true)}
  else{title-page(meta.title,s("abstract"),main-keys.join("、"),show-people:true)}
  if has(s("body")) or has(s("bibliography")) or has(s("appendix")){pagebreak(weak:true)}
  let hnum(..ns)={
    let n=ns.pos()
    if n.len()==1{[]}
    else{
      let pats=if english{("","(A)","1.","(1)")}else{("","（一）","1.","（1）")}
      numbering(pats.at(calc.min(n.len() - 1,3)),n.last())
    }
  }
  set heading(numbering:hnum)
  show heading:set text(font:main-font,size:12pt,weight:"bold")
  show heading.where(level:1):set align(center)
  show heading.where(level:1):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:2):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:3):set par(first-line-indent:0pt,justify:false)
  show heading.where(level:1):set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:2):set block(width:100%,above:12pt,below:12pt,sticky:true)
  show heading.where(level:3):set block(width:100%,above:12pt,below:6pt,sticky:true)
  show heading.where(level:4):it=>strong[#counter(heading).display(hnum)#it.body#if english{[. ]}else{[。 ]}]
  show heading.where(level:5):it=>strong[#counter(heading).display(hnum)#it.body#if english{[. ]}else{[。 ]}]
  show quote.where(block:true):set text(font:if english{latin-serif}else{zh-kai},style:if english{"italic"}else{"normal"},size:12pt)
  show quote.where(block:true):set block(above:12pt,below:12pt)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(position:top)
  show figure:set block(above:12pt,below:12pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure(supplement:if english{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if english{[Table]}else{[表]})
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(size:12pt)
    set par(first-line-indent:0pt,justify:false,leading:6pt,spacing:6pt)
    if c.numbering!=none{
      align(left,strong([#c.supplement #c.counter.display(c.numbering)]))
      parbreak()
    }
    align(left,if english{emph(c.body)}else{c.body})
    v(4pt)
  })
  set table(align:center+top)
  show table.cell:set text(size:12pt)
  show table.cell:set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if english{[Equation]}else{[式]})
  if has(s("body")){oni-run-in-headings(s("body"),levels:(4,5))}
  context {
    let notes=query(footnote)
    if notes.len()>0 or has(s("notes")){
      heading(numbering:none)[#if english{[Notes]}else{[附註]}]
      set text(size:10pt)
      set par(first-line-indent:0pt,hanging-indent:1.5em,leading:4pt,spacing:4pt)
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        [#box([#n.])#note-target(n) #f.body]
        parbreak()
      }
      if has(s("notes")){s("notes")}
    }
  }
  let manual=s("bib_manual")
  let all=slots.at("bib_entries",default:())
  if has(manual) or all.len()>0{
    heading(numbering:none)[#if english{[References]}else{[參考文獻]}]
    if has(manual){manual}
    if all.len()>0{
      let ordered=all.filter(e=>e.lang=="zh")+all.filter(e=>e.lang!="zh")
      oni-bib-default(mode:"hanging",entries:ordered,hanging-indent:2em,leading:6pt,entry-spacing:6pt)
    }
  }
  let render-appendix(doc, bare:none, transform:x=>x) = {
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let count=items.filter(it=>it.func()==heading and it.depth==1).len()
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { (if english{"Appendix"}else{"附錄"}) + (if count>1{" "+numbering("A",ns.first())}else{""}) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:if english{[Section]}else{[節]})
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:if english{[Equation]}else{[式]})
      transform(run.join())
    }}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none,if english{[Appendix]}else{[附錄]})}else{bare}
      counter(heading).update(1)
      counter(figure.where(kind:image)).update(0)
      counter(figure.where(kind:table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items{
      if it.func()==heading and it.depth==1{
        part(run)
        run=()
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        it
      }else{run.push(it)}
    }
    part(run)
  }
  if has(s("appendix")){render-appendix(s("appendix"),transform:x=>oni-run-in-headings(x,levels:(4,5)))}
  if english{
    if has(m("chinese_title")) or has(m("chinese_abstract")) or has(paired-zh){
      pagebreak(weak:true)
      oni-passage("zh-TW",title-page(m("chinese_title"),m("chinese_abstract"),paired-zh))
    }
  }else{
    if has(m("title_en")) or has(s("abstract-en")) or meta.keywords_en_list.len()>0{
      pagebreak(weak:true)
      title-page(m("title_en"),s("abstract-en"),meta.keywords_en_list.join(", "),en:true)
    }
  }
}
