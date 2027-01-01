#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": oni-bib-default

#let oni-template(meta: (:),slots: (:)) = {
  let meta = if meta.is_blind { meta + (ai_disclosure: meta.at("ai_disclosure_blind", default: "")) } else { meta }
  show: oni-academic-defaults.with(continued:(i,last)=>if i>0{block({[（續）];v(4pt)})},repeat-caption:true,quote-inset:(left:2.5em))
  show: oni-figures
  let m(k)=meta.at(k,default:"")
  let s(k)=slots.at(k,default:none)
  let has(x)=x not in (none,"",[])
  let attachment=m("document_kind")=="author-info"
  let authors=if not meta.is_blind{meta.authors}else{()}
  let tokens(x)=if has(x){str(x).split().filter(has)}else{()}
  let traditional=tokens(m("traditional_keys"))
  let wanted=tokens(m("order_keys"))
  set document(title:meta.title,author:authors.map(a=>a.name))
  set page(paper:"a4",margin:28mm,numbering:"-1-",number-align:bottom+center)
  set text(font:zh-serif,size:11pt,lang:"zh",region:"TW",top-edge:11pt,bottom-edge:0pt)
  set par(first-line-indent:(amount:2em,all:true),leading:6pt,spacing:6pt,justify:true)
  set footnote(numbering:"1")
  set footnote.entry(separator:line(length:40mm,stroke:.5pt),gap:3pt,clearance:8pt)
  show footnote.entry:set text(font:zh-serif,size:10pt,top-edge:10pt,bottom-edge:0pt)
  show footnote.entry:set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt)
  let row(c,face:zh-serif,size:11pt,weight:"regular",pos:left,above:5pt,below:5pt,sticky:false,indent:0pt)=if has(c){
    block(width:100%,above:above,below:below,sticky:sticky,{
      set text(font:face,size:size,weight:weight,top-edge:size,bottom-edge:0pt)
      set par(first-line-indent:(amount:indent,all:true),leading:6pt,spacing:6pt,justify:pos==left)
      align(pos,c)
    })
  }
  row(meta.title,size:18pt,weight:"bold",pos:center,above:14pt,below:14pt,sticky:true)
  if attachment{
    row([作者資料],weight:"bold",size:14pt,pos:center)
    for a in authors{
      row(a.name,size:12pt,weight:"bold",sticky:true)
      if has(a.at("name_en",default:"")){row(a.name_en,face:latin-serif)}
      let units=a.at("affiliation_list",default:())
      for u in units{
        if has(u.name){row(u.name)}
        if has(u.at("name_en",default:"")){row(u.name_en,face:latin-serif)}
      }
      if has(a.at("email",default:"")){row(a.email,face:latin-serif)}
    }
    if not meta.is_blind{
      if has(m("author_bio")){row([職稱：#m("author_bio")])}
      if has(m("contact")){row([聯絡資料：#m("contact")])}
      if has(m("funding")){row([資助項目：#m("funding")])}
      if has(s("acknowledgements")){row(s("acknowledgements"))}
    }
  }else{
    if authors.len()>0{row(authors.map(a=>a.name).join([、]),size:12pt,pos:center,above:0pt,below:8pt)}
    if has(s("abstract")){row(s("abstract"),indent:2em,above:8pt,below:8pt)}
    if meta.keywords_list.len()>0{row([#strong[關鍵詞：]#meta.keywords_list.join("　")],below:12pt)}
    set heading(numbering:(..v)=>{
      let n=v.pos()
      let patterns=("壹‧","一、","（一）","1.","（1）")
      str(numbering(patterns.at(calc.min(n.len()-1,4)),n.last())).replace("贰","貳").replace("叁","參").replace("陆","陸").replace("万","萬").replace("亿","億")
    })
    show heading:set text(font:zh-strong,size:11pt,weight:"bold")
    show heading:set par(first-line-indent:0pt,justify:false)
    show heading:set block(width:100%,above:8pt,below:8pt,sticky:true)
    set figure(numbering:"1",gap:4pt)
    show figure:set block(above:6pt,below:6pt)
    show figure.where(kind:image):set figure(supplement:[圖])
    show figure.where(kind:table):set figure(supplement:[表])
    show figure.where(kind:image):set figure.caption(position:bottom)
    show figure.where(kind:table):set figure.caption(position:top)
    set figure.caption(separator:h(.5em))
    show figure.caption:c=>block(width:100%,sticky:c.position==top,{
      set text(font:zh-serif,size:10pt)
      set par(first-line-indent:0pt,leading:4.8pt,spacing:4.8pt,justify:false)
      align(center,c)
      if c.position==top{v(4pt)}
    })
    set table(align:(x,y)=>if y==0{center+top}else{left+top})
    show table.cell:set text(size:10pt)
    show table.cell:set par(first-line-indent:0pt,leading:4pt,spacing:4pt,justify:false)
    set math.equation(numbering:"(1)",supplement:[式])
    s("body")
    let render-appendix(doc, bare:none, transform:x=>x) = {
    counter(heading).update(0)
    set heading(numbering:(..args)=>{
      let ns=args.pos()
      if ns.len()==1 { "附錄 " + numbering("A",ns.first()) + " " }
      else { numbering("A.1",..ns) + " " }
    },supplement:[节])
    let part(run)=if run.len()>0{context{
      let letter=numbering("A",calc.max(1,counter(heading).get().first()))
      let num(n)=letter+str(n)
      show figure.where(kind:image):set figure(numbering:num)
      show figure.where(kind:table):set figure(numbering:num)
      set math.equation(numbering:n=>"("+num(n)+")",supplement:[式])
      transform(run.join())
    }}
    let items=if doc.func()==[].func(){doc.children}else{(doc,)}
    let run=()
    if not items.any(it=>it.func()==heading and it.depth==1){
      if bare==none{heading(numbering:none)[附錄]}else{bare}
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
    if has(s("appendix")){render-appendix(s("appendix"), bare:{heading(numbering:none)[附錄]})}
    if has(s("notes")){s("notes")}
    if has(m("ai_disclosure")){row([AI使用說明：#m("ai_disclosure")])}
    let own-style=meta.at("style",default:none) in (none,"","https://cdn.jsdelivr.net/gh/onischolar/templates@main/journals/international/bulletin-institute-history-philology-academia-sinica-submission/references.csl")
    let entries=slots.at("bib_entries",default:()).map(e=>{
      let copy=e
      if own-style and e.label!=none{
        let old-line=e.type=="classic" or e.key in traditional or e.id in traditional
        copy.insert("body",if old-line {[#e.label，#e.body]}else{[#e.label#linebreak()#e.body]})
      }
      copy.insert("label",none)
      copy
    })
    let manual=s("bib_manual")
    if has(manual) or entries.len()>0{
      row([引用書目],face:zh-strong,size:13pt,weight:"bold",pos:center,above:12pt,sticky:true)
      if has(manual){manual}
      if not own-style and slots.bib_entries.any(e=>e.label!=none){
        oni-bib-default(mode:"hanging",entries:slots.bib_entries,hanging-indent:2em,leading:5pt,entry-spacing:5pt)
      }else{
        let is-old(e)=e.type=="classic" or e.key in traditional or e.id in traditional
        let is-web(e)=e.type in ("webpage","post","post-weblog")
        let old=entries.filter(is-old)
        let web=entries.filter(e=>not is-old(e) and is-web(e))
        let modern=entries.filter(e=>not is-old(e) and not is-web(e))
        let sort(e,western:false)={
          let a=wanted.position(k=>k==e.key or k==e.id)
          if a==none{wanted.len()+if western{e.order}else{e.index}}else{a}
        }
        let ordered(es,western:false)=es.sorted(key:e=>sort(e,western:western))
        let bib-group(es,caption,weight:"bold",western:false)=if es.len()>0{
          row(caption,weight:weight,sticky:true)
          oni-bib-default(mode:"hanging",entries:ordered(es,western:western),hanging-indent:2em,leading:5pt,entry-spacing:5pt)
        }
        bib-group(old,[一‧傳統文獻])
        if modern.len()>0{
          row([#if old.len()>0{[二]}else{[一]}‧近人論著],weight:"bold",sticky:true)
          bib-group(modern.filter(e=>e.lang=="zh"),[中文],weight:"regular")
          bib-group(modern.filter(e=>e.lang=="ja"),[日文],weight:"regular")
          bib-group(modern.filter(e=>e.lang not in ("zh","ja")),[西文],weight:"regular",western:true)
        }
        bib-group(web,[#numbering("一",1 + int(old.len()>0) + int(modern.len()>0))‧網路資訊])
      }
    }
    if has(m("title_en")){row(m("title_en"),face:latin-serif,size:14pt,weight:"bold",pos:center,above:12pt,sticky:true)}
    if has(s("abstract-en")){row(s("abstract-en"),face:latin-serif,indent:2em)}
    if meta.keywords_en_list.len()>0{row([#strong[Keywords: ]#meta.keywords_en_list.join(", ")],face:latin-serif)}
    if not meta.is_blind and has(s("acknowledgements")){row([致謝：#s("acknowledgements")],size:10pt)}
  }
}
