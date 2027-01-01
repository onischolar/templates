#import "/__oni__/prelude.typ": *

#let oni-template(meta: (:),slots: (:))={
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true)
  show: oni-caption-en-above
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let named=not meta.is_blind
  let authors=if named{meta.authors}else{()}
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:25.4mm,numbering:"1",number-align:bottom+center)
  set text(font:zh-serif,size:12pt,lang:"zh",region:"TW",top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:100%,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:5pt,spacing:5pt)
  let row(c,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:0pt,leading:size*.5,spacing:size*.5,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,size:18pt,weight:"bold",pos:center,above:12pt,below:18pt,sticky:true)
  if authors.len()>0{
    row(authors.map(a=>a.name).join("、"),size:12pt,pos:center,above:0pt,below:10pt,sticky:true)
    for a in authors{
      let units=a.at("affiliation_list",default:()).map(u=>u.at("name",default:"")).filter(has).dedup()
      let details=units+("email","address","phone").map(k=>a.at(k,default:"")).filter(has)
      if details.len()>0{row([#a.name：#details.join("；")],size:10pt,pos:center,above:0pt,below:4pt)}
    }
  }
  if has(s("abstract")){row([#strong[摘要：]#s("abstract")])}
  if meta.keywords_list.len()>0{row([#strong[關鍵詞：]#meta.keywords_list.join("、")],below:12pt)}
  set heading(numbering:(..v)=>{
    let n=v.pos()
    let formats=("壹、","一、","（一）","1.","（1）")
    numbering(formats.at(calc.min(n.len()-1,4)),n.last()).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
  })
  show heading:set text(font:zh-strong,size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure.where(kind:image):set figure(supplement:[圖])
  show figure.where(kind:table):set figure(supplement:[表])
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.where(kind:table):set figure.caption(position:top)
  set figure.caption(separator:h(.5em))
  show figure.caption:c=>block(width:100%,sticky:c.position==top,{
    set text(size:10pt)
    set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
    align(center,c)
    if c.position==top{v(4pt)}
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:10.5pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:[式])
  s("body")
  if has(s("appendix")){context{
      let prior-head=counter(heading).get()
      let prior-fig=counter(figure.where(kind:image)).get()
      let prior-tab=counter(figure.where(kind:table)).get()
      let prior-eq=counter(math.equation).get()
      {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-has-title=ap-items.any(x=>x.func()==heading and x.depth==1)
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[附錄 #numbering("A",nums.first())]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:[附錄])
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
        heading(numbering:none)[附錄 A]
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
    }
      counter(heading).update(prior-head)
      counter(figure.where(kind:image)).update(prior-fig)
      counter(figure.where(kind:table)).update(prior-tab)
      counter(math.equation).update(prior-eq)
    }}
  if has(s("figures")){s("figures")}
  if has(s("tables")){s("tables")}
  if has(s("notes")){s("notes")}
  if named and has(s("acknowledgements")){row([誌謝],weight:"bold",sticky:true);s("acknowledgements")}
  if has(s("bib_manual")){footnote(s("bib_manual"))}
}
