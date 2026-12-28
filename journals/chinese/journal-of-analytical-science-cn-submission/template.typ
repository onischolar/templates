#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib

#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures.with(translated:(image:[Fig.],table:[Table]))
  let get(k)=meta.at(k,default:"")
  let slot(k)=slots.at(k,default:none)
  let has(c)=c not in (none,"",[],[ ])
  let authors=if meta.is_blind{()}else{meta.authors}
  let raw=authors.map(a=>a.affiliation_list).flatten().filter(u=>has(u.name))
  let units=raw.dedup(key:u=>u.name)
  let eng(u)=raw.find(x=>x.name==u.name and has(x.at("name_en",default:"")))
  let ids(a,en:false)=a.affiliation_list.filter(u=>has(u.name) and (not en or eng(u)!=none)).map(u=>str(units.position(x=>x.name==u.name)+1)).dedup()
  let corr(a)=has(get("corresponding_index")) and str(authors.position(x=>x==a)+1)==str(get("corresponding_index"))
  let names(en:false)=authors.map(a=>{
    let n=a.at(if en{"name_en"}else{"name"},default:"")
    if has(n){[#n#if corr(a){super("*")}#if ids(a,en:en).len()>0{super(ids(a,en:en).join(","))}]}
  }).filter(has).join(if en{[, ]}else{[，]})
  let addresses(en:false)=units.enumerate().filter(((i,u))=>not en or eng(u)!=none).map(((i,u))=>[
    #(i+1). #if en{eng(u).name_en}else{u.name}
  ]).join(if en{[; ]}else{[；]})
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:2cm,numbering:"1",number-align:center+bottom)
  set text(font:zh-serif,size:12pt,lang:"zh",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  let centered(c,fs:10.5pt,face:zh-serif,pitch:21pt,gap:5pt,bold:false,sticky:false)=if has(c){
    block(width:100%,above:gap,below:gap,sticky:sticky,{
      set text(font:face,size:fs,weight:if bold{"bold"}else{"regular"},top-edge:fs,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - fs,spacing:pitch - fs,justify:false)
      align(center,c)
    })
  }
  let summary(c,face:zh-serif,pitch:18pt)=if has(c){
    block(width:100%,above:4pt,below:4pt,{
      set text(font:face,size:12pt,top-edge:12pt,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:pitch - 12pt,spacing:pitch - 12pt,justify:true)
      align(left,c)
    })
  }
  let notes=()
  if not meta.is_blind{
    if has(get("funding")){notes.push([基金项目：#get("funding")])}
    if has(get("corresponding")){notes.push([通信作者：#get("corresponding")])}
    else{for a in authors.filter(a=>corr(a) and has(a.at("email",default:""))){notes.push([通信作者：#a.name，#a.email])}}
    if has(get("author_profile")){notes.push([第一作者：#get("author_profile")])}
  }
  let note-body=if notes.len()>0{
    set text(font:zh-serif,size:9pt,top-edge:9pt,bottom-edge:0pt)
    set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
    line(length:30%,stroke:.45pt)
    for n in notes{block(width:100%,n)}
  }
  if notes.len()>0{
    context{
      if measure(note-body,width:170mm).height < 140pt{
        place(bottom,float:true,clearance:7pt,note-body)
      }else{note-body}
    }
  }
  centered(meta.title,fs:15pt,pitch:30pt,bold:true,sticky:true)
  centered(names(),sticky:true)
  if has(addresses()){centered([（#addresses()）])}
  if has(slot("abstract")){summary([#strong[摘要：]#slot("abstract")],pitch:24pt)}
  if meta.keywords_list.len()>0{summary([#strong[关键词：]#meta.keywords_list.join("；")],pitch:24pt)}
  show footnote.entry:set text(font:zh-serif,size:9pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt)
  set heading(numbering:"1.1")
  show heading:set text(font:zh-serif,size:12pt,weight:"bold")
  show heading:set par(first-line-indent:0pt,leading:6pt,justify:false)
  show heading:set block(above:6pt,below:6pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  set figure.caption(separator:h(.5em))
  show figure.caption:set text(size:9pt,weight:"bold",top-edge:9pt)
  show figure.caption:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  show figure.caption:c=>block(width:100%,sticky:c.position==top,align(center,c))
  show figure:set block(above:6pt,below:6pt)
  set table(align:left+top)
  show table.cell:set text(size:9pt)
  show table.cell:set par(first-line-indent:0pt,leading:4.5pt,spacing:4.5pt,justify:false)
  set math.equation(numbering:"(1)",number-align:end)
  {
    show heading.where(level:1,numbering:"1.1"):h=>if h.body in ([引言],[Introduction],[前言]){
      heading(level:1,numbering:none,h.body)
      counter(heading).update(0)
    }else{h}
    slot("body")
  }
  if not meta.is_blind and has(slot("acknowledgements")){summary([致谢：#slot("acknowledgements")])}
  if has(slot("appendix")){{
      let ap-content=slot("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附录 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附录])
      let render-appendix(run,index)={
        counter(figure.where(kind:image)).update(0)
        counter(figure.where(kind:table)).update(0)
        counter(math.equation).update(0)
        let ap-number(n)=numbering("A1",index,n)
        show figure.where(kind:image):set figure(numbering:ap-number)
        show figure.where(kind:table):set figure(numbering:ap-number)
        set math.equation(numbering:n=>[(#ap-number(n))])
        run.join()
      }
      if not ap-has-title {
        heading(numbering:none)[附录 A]
        counter(heading).update(1)
        render-appendix(ap-items,1)
      }else{
        let ap-run=()
        let ap-index=1
        let ap-started=false
        for it in ap-items {
          if it.func()==heading and it.depth==1 {
            if ap-started {
              render-appendix(ap-run,ap-index)
              ap-run=()
              ap-index+=1
            }
            ap-started=true
          }
          ap-run.push(it)
        }
        render-appendix(ap-run,ap-index)
      }
    }}
  if has(slot("bibliography")) or has(slot("bib_manual")){
    block(width:100%,above:6pt,below:6pt,sticky:true,strong[参考文献：])
    render-bib(slot("bibliography"),size:10.5pt,leading:5.25pt,hanging-indent:1.5em)
  }
  if has(get("title_en")) or has(slot("abstract-en")) or meta.keywords_en_list.len()>0{
    centered(get("title_en"),fs:15pt,face:latin-serif,pitch:22.5pt,bold:true,sticky:true)
    centered(names(en:true),face:latin-serif,fs:12pt,pitch:18pt,sticky:true)
    if has(addresses(en:true)){centered([( #addresses(en:true) )],face:latin-serif,fs:12pt,pitch:18pt)}
    if has(slot("abstract-en")){summary([#strong[Abstract: ]#slot("abstract-en")],face:latin-serif)}
    if meta.keywords_en_list.len()>0{summary([#strong[Key words: ]#meta.keywords_en_list.join("; ")],face:latin-serif)}
  }
}
