#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let note-target(n)=label("fiction-note-"+str(n))
  let number-note(n)=[（#n）]
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:(x:28mm,y:25mm),numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:7pt,spacing:7pt,justify:true)
  set footnote(numbering:number-note)
  set footnote.entry(separator:[],clearance:0pt,gap:0pt)
  show footnote.entry:_=>[]
  show footnote:f=>context{
    let n=counter(footnote).at(f.location()).first()
    super(link(note-target(n),number-note(n)))
  }
  let row(c,fs:12pt,face:zh-serif,weight:"regular",where:left)=block(width:100%,{
    set text(font:face,size:fs,weight:weight,top-edge:fs,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:where==left)
    align(where,c)
  })
  row(meta.title,fs:20pt,weight:"bold",where:center)
  if has(get("subtitle")){row([——#get("subtitle")],fs:16pt,where:center)}
  if authors.len()>0{row(authors.map(a=>a.name).join("　"),fs:14pt,where:center)}
  if has(slot("abstract")){row([#strong[摘　要：]#slot("abstract")],fs:11pt)}
  if meta.keywords_list.len()>0{row([#strong[关键词：]#meta.keywords_list.join("；")],fs:11pt)}
  if has(get("title_en")){row(get("title_en"),face:latin-serif,weight:"bold",fs:14pt,where:center)}
  if has(slot("abstract-en")){row([#strong[Abstract:] #slot("abstract-en")],face:latin-serif,fs:11pt)}
  if meta.keywords_en_list.len()>0{row([#strong[Keywords:] #meta.keywords_en_list.join("; ")],face:latin-serif,fs:11pt)}
  set heading(numbering:(..ns)=>{
    let a=ns.pos()
    let n=a.last()
    if a.len()==1{[#numbering("一",n)、]}
    else if a.len()==2{[（#numbering("一",n)）]}
    else if a.len()==3{[#n.]}
    else{[（#n）]}
  },supplement:none)
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:7pt,justify:false)
  show heading:set block(above:7pt,below:7pt,sticky:true)
  show heading:h=>if h.level==1{align(center,h)}else{align(left,h)}
  set figure(numbering:"1",gap:5pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:10.5pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:7pt,below:7pt)
  set table(align:left+top)
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
  set math.equation(numbering:"(1)")
  slot("body")
  if has(slot("appendix")){heading(numbering:none)[附录];slot("appendix")}
  if not meta.is_blind and has(slot("acknowledgements")){heading(numbering:none)[致谢];slot("acknowledgements")}
  for a in authors{
    let units=a.affiliation_list.map(u=>u.name).filter(has)
    row([#a.name#if units.len()>0{[　#units.join("；")]}],where:right,fs:11pt)
  }
  context{
    let notes=query(footnote)
    if notes.len()>0 or has(slot("notes")) or (has(slot("bibliography")) and (has(slot("bib_manual")) or (meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")))){
      block(width:100%,sticky:true,above:8pt,below:5pt,{
        set par(first-line-indent:0pt)
        strong[注释：]
      })
      for f in notes{
        let n=counter(footnote).at(f.location()).first()
        block(width:100%,{
          set text(size:10.5pt)
          set par(first-line-indent:0pt,hanging-indent:2em,leading:5pt,spacing:5pt)
          [#number-note(n)#note-target(n)#f.body]
        })
      }
      if has(slot("notes")){slot("notes")}
      let other-style=meta.at("style",default:none) not in (none,"","https://cdn.jsdelivr.net/gh/zotero-chinese/styles@main/src/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6/%E5%8E%86%E5%8F%B2%E7%A0%94%E7%A9%B6.csl")
      if has(slot("bibliography")) and (has(slot("bib_manual")) or other-style){parbreak();render-bib(slot("bibliography"),size:10.5pt,leading:5pt,hanging-indent:2em)}
    }
  }
  if authors.len()>0{
    if has(get("funding")){row([基金项目：#get("funding")],fs:10.5pt)}
    if has(get("author_bio")){row([作者简介：#get("author_bio")],fs:10.5pt)}
    if has(get("contact")){row([联系方式：#get("contact")],fs:10.5pt)}
    for a in authors{
      if has(a.at("email",default:"")){row([#a.name：#a.email],fs:10.5pt)}
    }
  }
}
