#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:), slots: (:))={
  let render-appendix(doc, appendix-label: "附录") = {
    if doc in (none, [], [ ]) { return }
    counter(heading).update(0)
    set heading(numbering: (..args) => {
      let ns = args.pos()
      if ns.len() == 1 { appendix-label + " " + numbering("A", ns.first()) }
      else { numbering("A.1", ..ns) }
    }, supplement: text(appendix-label))
    let part(run) = if run.len() > 0 { context {
      let letter = numbering("A", calc.max(1, counter(heading).get().first()))
      let num(n) = letter + str(n)
      show figure.where(kind: image): set figure(numbering: num)
      show figure.where(kind: table): set figure(numbering: num)
      set math.equation(numbering: n => "(" + num(n) + ")", supplement: [式])
      run.join()
    }}
    let items = if doc.func() == [].func() { doc.children } else { (doc,) }
    let run = ()
    if not items.any(it => it.func() == heading and it.depth == 1) {
      heading[ ]
      counter(figure.where(kind: image)).update(0)
      counter(figure.where(kind: table)).update(0)
      counter(math.equation).update(0)
    }
    for it in items {
      if it.func() == heading and it.depth == 1 {
        part(run)
        run = ()
        counter(figure.where(kind: image)).update(0)
        counter(figure.where(kind: table)).update(0)
        counter(math.equation).update(0)
        it
      } else { run.push(it) }
    }
    part(run)
  }
  show: oni-academic-defaults
  let present(x)=x not in (none,"",[],[ ])
  let field(k)=meta.at(k,default:"")
  let part(k)=slots.at(k,default:none)
  let tc=meta.at("lang",default:"zh-TW") in ("zh-TW","zh-HK","zh-Hant")
  let loc(s,t)=if tc{t}else{s}
  let people=if meta.is_blind{()}else{meta.authors}
  let affiliations=people.map(p=>p.at("affiliation_list",default:())).flatten()
  let units=affiliations.map(a=>a.name).filter(present).dedup()
  set document(title:meta.title,author:people.map(p=>p.name))
  set page(paper:"a4",margin:(x:26.5mm,y:25mm),numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",region:if tc{"TW"}else{"CN"},top-edge:1em,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6.5pt,spacing:6.5pt,justify:true)
  // Both citation-generated and explicitly entered footnotes are gathered at the end.
  set footnote(numbering:"①")
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:f=>none
  let note-target(n)=label("macao-endnote-"+str(n))
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-target(n),numbering("①",n)))
  }
  let row(c,font:zh-serif,size:11pt,weight:"regular",pos:left,after:6pt,keep:false)=block(width:100%,below:after,sticky:keep,{
    set text(font:font,size:size,weight:weight)
    set par(first-line-indent:0pt,leading:5.5pt,spacing:5.5pt,justify:pos==left)
    align(pos,c)
  })
  let names(en:false)=people.map(p=>{
    let e=p.at("name_en",default:"")
    if en and present(e){e}else{p.name}
  }).join(if en{", "}else{"　"})
  let organizations(en:false)={
    let out=()
    for n in units{
      let u=affiliations.find(x=>x.name==n and present(x.at("name_en",default:"")))
      let s=if en{if u!=none{u.name_en}}else{n}
      if present(s){out.push(s)}
    }
    out.join(if en{"; "}else{"；"})
  }
  let title()={
    if present(meta.title){row(meta.title,size:23pt,weight:"bold",pos:center,after:14pt,keep:present(field("subtitle")) or people.len()>0)}
    if present(field("subtitle")){row([——#field("subtitle")],size:15pt,pos:center,keep:people.len()>0)}
  }
  let identity()={
    if people.len()>0{
      row(names(),font:zh-kai,size:13.5pt,pos:center,keep:present(organizations()))
      if present(organizations()){row(organizations(),font:zh-kai,size:10.5pt,pos:center)}
    }
  }
  let details()={
    for (k,l) in (("author_bio",loc("作者简介：","作者簡介：")),("funding",loc("基金项目：","基金項目：")),("contact_address",loc("联系资料：","聯繫資料：")),("corresponding_info",loc("通信作者：","通信作者："))){
      if not meta.is_blind and present(field(k)){row([#strong[#l]#field(k)])}
    }
  }
  if field("output_type")=="author-page"{
    row(loc("作者资料","作者資料"),font:zh-strong,size:16pt,pos:center,after:12pt)
    title()
    if present(field("title_en")){row(field("title_en"),font:latin-serif,size:14pt,pos:center)}
    identity()
    if people.any(p=>present(p.at("name_en",default:""))){row(names(en:true),font:latin-serif,pos:center)}
    if present(organizations(en:true)){row(organizations(en:true),font:latin-serif,pos:center)}
    details()
  }else{
    title()
    if people.len()>0{row(names(),font:zh-kai,size:13.5pt,pos:center,after:14pt)}
    if present(part("abstract")) or meta.keywords_list.len()>0 or present(field("clc")) or present(field("document_code")){
      block(width:100%,inset:(x:6mm,y:5pt),stroke:(top:.5pt,bottom:.5pt),{
        if present(part("abstract")){row([#strong[\[提　要\]] #part("abstract")],font:zh-kai,size:10pt,after:4pt)}
        if meta.keywords_list.len()>0{row([#strong[\[#loc("关键词","關鍵詞")\]] #meta.keywords_list.join("　")],font:zh-kai,size:10pt,after:4pt)}
        let codes=()
        for (k,l) in (("clc",loc("中图分类号","中圖分類號")),("document_code",loc("文献标识码","文獻標識碼"))){
          if present(field(k)){codes.push([#strong[\[#l\]] #field(k)])}
        }
        if codes.len()>0{row(codes.join(h(1em)),size:9.5pt,after:0pt)}
      })
    }
    set heading(numbering:(..ns)=>{
      let n=ns.pos()
      if n.len()==1{numbering("一、",n.last())}
      else if n.len()==2{[（#numbering("一",n.last())）]}
      else if n.len()==3{numbering("1.",n.last())}
      else if n.len()==4{[（#n.last()）]}
      else{numbering("①",n.last())}
    })
    show heading:set text(font:zh-serif,size:11pt,weight:"regular")
    show heading.where(level:1):set text(font:zh-strong,size:12pt,weight:"bold")
    show heading:set par(first-line-indent:2em,leading:6.5pt,spacing:6.5pt,justify:false)
    show heading:set align(left)
    show heading.where(level:1):set align(center)
    show heading.where(level:1):set par(first-line-indent:0pt)
    show heading:set block(above:8pt,below:6.5pt,sticky:true)
    show ref:it=>if it.element!=none and it.element.func()==heading and it.element.numbering==none{link(it.target,it.element.body)}else{it}
    set figure(numbering:"1")
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:loc([图],[圖]))
    show figure.where(kind:table):set figure(supplement:[表],gap:4pt)
    set figure.caption(separator:h(.5em))
    show figure.caption:set text(size:10pt)
    show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show table.cell:set text(size:9.5pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    show:oni-figures.with(layout:p=>{
      p.words
      if p.kind==table{
        block(width:100%,sticky:true,below:7pt,align(center,p.captions))
        align(center,p.body)
      }else{
        align(center,p.body)
        align(center,p.captions)
      }
      if p.note!=none{block(width:100%,above:4pt,align(left,text(size:9.5pt,p.note)))}
      // These footnotes belong to the endnote sequence, not under the figure.
    })
    set math.equation(numbering:"(1)",number-align:end)
    if present(part("body")){part("body")}
    if present(part("appendix")){render-appendix(part("appendix"), appendix-label: if tc{"附錄"}else{"附录"})}
    if not meta.is_blind and present(part("acknowledgements")){heading(numbering:none,loc([致谢],[致謝]));part("acknowledgements")}
    context{
      let notes=query(footnote)
      if notes.len()>0{
        row(loc("注释","注釋"),font:zh-strong,size:11pt,keep:true)
        for f in notes{
          let n=counter(footnote).at(f.location()).first()
          block(width:100%,{
            set text(font:zh-kai,size:10pt)
            set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
            [#numbering("①",n)#note-target(n) #f.body]
          })
        }
      }
    }
    // The guide excludes works already quoted in the notes from the reference list.
    if present(part("bib_manual")){row(loc("参考文献","參考文獻"),font:zh-strong,keep:true);part("bib_manual")}
    if present(field("title_en")) or present(part("abstract-en")) or meta.keywords_en_list.len()>0{
      if present(field("title_en")){row(field("title_en"),font:latin-serif,size:15pt,weight:"bold",pos:center,keep:people.len()>0)}
      if people.len()>0{row(names(en:true),font:latin-serif,pos:center)}
      if present(organizations(en:true)){row(organizations(en:true),font:latin-serif,pos:center)}
      if present(part("abstract-en")){row([#strong[Abstract: ]#part("abstract-en")],font:latin-serif)}
      if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join("; ")],font:latin-serif)}
    }
    if not meta.is_blind{if present(organizations()){row([#strong[#loc("作者单位：","作者單位：")]#organizations()])};details()}
  }
}
