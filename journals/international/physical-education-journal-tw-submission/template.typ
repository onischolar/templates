#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:))={
  let slots = if meta.is_blind {slots + ("ai-disclosure": slots.at("ai-disclosure-blind", default: none))} else {slots}
  let en=meta.lang_code=="en"
  let m(k)=meta.at(k,default:"")
  let both-zh=meta.lang_code!="en" and slots.at("abstract",default:none) not in (none,[],[ ],"") and slots.at("abstract-zh",default:none) not in (none,[],[ ],"")
  let s(k)=if k=="abstract" and meta.lang_code!="en" and slots.at(k,default:none) in (none,[],[ ],""){slots.at("abstract-zh",default:none)}else{slots.at(k,default:none)}
  let has(c)=c not in (none,"",[])
  let named=not meta.is_blind
  let au=if named{meta.authors}else{()}
  let face=if en{latin-serif}else{zh-serif}
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({if en{[(continued)]}else{[（續）]};v(4pt)})},repeat-caption:true,table-align:left)
  show: oni-figures
  set document(title:meta.title,author:au.map(a=>a.name))
  set page(paper:"a4",margin:(left:30mm,right:25mm,top:25mm,bottom:25mm),numbering:"1",number-align:bottom+center,header:if has(m("running_title")){align(right,text(font:face,size:10pt,m("running_title")))}else{none})
  set text(font:face,size:12pt,lang:if en{"en"}else{"zh"},region:if en{none}else{"TW"},top-edge:12pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:if en{.5in}else{2em},all:true),leading:6pt,spacing:6pt,justify:not en)
  set par.line(numbering:if named{none}else{n=>text(font:latin-serif,size:8pt,str(n))},numbering-scope:"page",number-margin:left,number-align:right,number-clearance:10pt)
  show figure:set par.line(numbering:none)
  show table:set par.line(numbering:none)
  show raw:set par.line(numbering:none)
  show footnote.entry:set par.line(numbering:none)
  set footnote.entry(separator:line(length:45mm,stroke:.5pt),clearance:8pt,gap:3pt)
  show footnote.entry:set text(font:face,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4pt,spacing:4pt)
  let row(c,f:face,size:12pt,weight:"regular",pos:left,above:6pt,below:6pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:f,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:not en and pos==left)
      align(pos,c)
    })
  }
  let note={
    if has(m("corresponding")){if en{[Corresponding author: ]}else{[聯絡作者：]};m("corresponding");linebreak()}
    if has(m("contact")){m("contact");linebreak()}
    for a in au{if has(a.at("email",default:"")){[#a.name：#a.email];linebreak()}}
    if has(m("funding")){m("funding");linebreak()}
    if has(m("author_bio")){m("author_bio")}
  }
  let star=named and au.len()>0 and has(note)
  set footnote(numbering:n=>str(calc.max(1,n - if star{1}else{0})))
  row(meta.title,f:if en{latin-serif}else{zh-strong},size:18pt,weight:"bold",pos:center,above:12pt,below:18pt,sticky:true)
  if au.len()>0{
    let names = {
      for (i,a) in au.enumerate(){
        if i>0{if en{[, ]}else{[、]}}
        let n = a.name
        [#n]
        if star and (a.name==m("corresponding") or (not has(m("corresponding")) and i==0)){footnote(numbering:"*",note)}
      }
    }
    row(names,size:14pt,pos:center,sticky:true)
    for a in au{for u in a.at("affiliation_list",default:()){if has(u.name){row([#a.name　#u.name],size:11pt,pos:center,above:2pt,below:2pt)}}}
    if star and has(m("corresponding")) and not au.any(a=>a.name==m("corresponding")){row(footnote(numbering:"*",note))}
  }
  if has(s("abstract")){
    row(if en{[Abstract]}else{[摘要]},weight:"bold",size:14pt,pos:center,sticky:true)
    row(s("abstract"),indent:if en{.5in}else{2em})
    if both-zh{row([另填的中文摘要仍保留於原稿，請合併至主摘要後提交。])}
  }
  if meta.keywords_list.len()>0{row([#strong(if en{[Keywords: ]}else{[關鍵詞：]})#meta.keywords_list.join(if en{", "}else{"、"})],below:16pt)}
  set heading(numbering:if en{none}else{(..n)=>{
    let v=n.pos()
    let p=("壹、","一、","（一）","1、","(1)","a、","(a)")
    if v.len()==1 and v.last()<=10{("壹","貳","參","肆","伍","陸","柒","捌","玖","拾").at(v.last() - 1)+"、"}else{str(numbering(p.at(calc.min(v.len() - 1,6)),v.last())).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")}
  }})
  show heading:set text(font:if en{latin-serif}else{zh-strong},size:12pt,weight:"bold")
  show heading.where(level:1):set text(size:14pt)
  show heading.where(level:1):set align(center)
  show heading:set par(first-line-indent:0pt,justify:false)
  show heading:set block(width:100%,above:9pt,below:9pt,sticky:true)
  show quote.where(block:true):it=>block(width:100%,above:12pt,below:12pt,inset:(left:2em,right:2em),{
    set text(font:if en{latin-serif}else{zh-kai},size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt)
    it.body
  })
  set figure(numbering:"1",gap:4pt)
  show figure:set block(above:6pt,below:6pt)
  show figure:set align(left)
  show figure.where(kind:image):set figure(supplement:if en{[Figure]}else{[圖]})
  show figure.where(kind:table):set figure(supplement:if en{[Table]}else{[表]})
  set figure.caption(position:top)
  show figure.caption:c=>block(width:100%,sticky:true,{
    set text(font:face,size:12pt)
    set par(first-line-indent:0pt,leading:6pt,spacing:6pt,justify:false)
    if c.numbering!=none{
      align(left,strong([#c.supplement#h(.3em)#c.counter.display(c.numbering)]))
      parbreak()
    }
    align(left,emph(c.body))
    v(4pt)
  })
  set table(align:(x,y)=>if y==0{center+top}else{left+top})
  show table.cell:set text(size:11pt)
  show table.cell:set par(first-line-indent:0pt,leading:5pt,spacing:5pt,justify:false)
  set math.equation(numbering:"(1)",supplement:if en{[Equation]}else{[式]})
  if has(s("body")){s("body")}
  if has(s("appendix")){context{
      let prior-head=counter(heading).get()
      let prior-fig=counter(figure.where(kind:image)).get()
      let prior-tab=counter(figure.where(kind:table)).get()
      let prior-eq=counter(math.equation).get()
      {
      let ap-content=s("appendix")
      let ap-items=ap-content.fields().at("children",default:(ap-content,))
      let ap-count=ap-items.filter(x=>x.func()==heading and x.depth==1).len()
      let ap-has-title=ap-count>0
      counter(heading).update(0)
      let ap-heading(..ns)={
        let nums=ns.pos()
        if nums.len()==1 {[#if en{[Appendix]}else{[附錄]}#if ap-count>1{[ #numbering("A",nums.first())]}]}
        else {numbering("A.1",..nums)}
      }
      set heading(numbering:ap-heading,supplement:if en{[Appendix]}else{[附錄]})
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
        heading(numbering:none)[#if en{[Appendix]}else{[附錄]}]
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
  if has(m("ethics_approval")){row([#strong(if en{[Ethics approval: ]}else{[倫理審查：]})#m("ethics_approval")])}
  if has(s("ai-disclosure")){row(if en{[AI Use Statement]}else{[AI 使用聲明]},weight:"bold",sticky:true);s("ai-disclosure")}
  if named and has(s("acknowledgements")){row(if en{[Acknowledgments]}else{[誌謝]},weight:"bold",sticky:true);s("acknowledgements")}
  let all=s("bib_entries")
  let entries=if all==none{()}else{all}
  let manual=s("bib_manual")
  if entries.len()>0 or has(manual){
    pagebreak(weak:true)
    row(if en{[References]}else{[引用文獻]},f:if en{latin-serif}else{zh-strong},size:14pt,weight:"bold",pos:center,sticky:true,below:12pt)
    if has(manual){row(manual)}
    let order=if has(m("order_keys")){str(m("order_keys")).split().filter(has)}else{()}
    let sorted(es)=if order.len()==0{es}else{es.sorted(key:e=>{
      let idx=order.position(x=>x==e.key or x==e.id)
      if idx==none{(1,e.order)}else{(0,idx)}
    })}
    for es in (entries.filter(e=>e.lang=="zh"),entries.filter(e=>e.lang!="zh")){
      if es.len()>0{oni-bib-default(mode:"hanging",entries:sorted(es),hanging-indent:2em,leading:6pt,entry-spacing:6pt)}
    }
  }
  let translated-title=if en{m("title_zh")}else{m("title_en")}
  let translated=if en{s("abstract-zh")}else{s("abstract-en")}
  let kw=if en{m("keywords_zh")}else{meta.keywords_en_list.join(", ")}
  if has(translated-title) or has(translated) or has(kw){
    pagebreak(weak:true)
    let f=if en{zh-serif}else{latin-serif}
    let local(c)=if en{oni-passage("zh-TW",c)}else{c}
    row(local(translated-title),f:f,size:16pt,weight:"bold",pos:center,above:12pt,below:16pt,sticky:true)
    if au.len()>0{
      row(local(au.map(a=>{let n=if en{a.name}else{a.at("name_en",default:"")};if has(n){n}else{a.name}}).join(if en{"、"}else{", "})),f:f,size:13pt,pos:center,sticky:true)
      for a in au{for u in a.at("affiliation_list",default:()){let v=if en{u.name}else{u.at("name_en",default:"")};if has(v){row(local(v),f:f,size:11pt,pos:center,above:2pt,below:2pt)}}}
    }
    if has(translated){row(local(if en{[摘要]}else{[Abstract]}),f:f,weight:"bold",pos:center,sticky:true);row(local(translated),f:f,indent:if en{2em}else{.5in})}
    if has(kw){row(local([#strong(if en{[關鍵詞：]}else{[Keywords: ]})#kw]),f:f)}
  }
}
