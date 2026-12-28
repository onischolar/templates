#import "/__oni__/prelude.typ": *
#import "/__oni__/bib.typ": render-bib
#let oni-template(meta:(:),slots:(:))={
  show: oni-academic-defaults
  show: oni-figures
  let s(k)=slots.at(k,default:none)
  let get(k,d:"")=meta.at(k,default:d)
  let has(v)=v not in (none,"",[],[ ])
  let h(t)=block(above:10pt,below:5pt,sticky:true,width:100%,text(weight:"bold",t))
  set heading(numbering:"1.1")
  show heading:set block(above:9pt,below:5pt,sticky:true)
  show heading:set text(size:14pt,weight:"bold")
  set figure(gap:6pt)
  show figure.caption:set block(width:100%,sticky:true)
  show figure.where(kind:table):set figure.caption(position:top)
  show figure.where(kind:image):set figure.caption(position:bottom)
  show figure.caption:set par(leading:4pt,spacing:4pt)
  set table(align:left+top,inset:4pt)
  show table.cell:set par(leading:4pt,spacing:4pt)
  let bib()=if has(s("bib_manual")) or has(s("bibliography")) or slots.at("bib_entries",default:()).len() > 0{render-bib(slots.bibliography,size:10pt,leading:4pt,entry-spacing:5pt)}

  set document(title:if has(get("title")){get("title")}else{"留學獎學金研究計畫"},author:())
  set page(paper:"a4",margin:(left:25mm,right:20mm,top:15mm,bottom:15mm),numbering:"1")
  set text(font:zh-kai,size:14pt,top-edge:14pt,bottom-edge:0pt)
  set par(leading:11pt,spacing:11pt,first-line-indent:0pt)
  [【附錄四】]
  v(15pt)
  align(center,{set text(size:20pt,weight:"bold");set par(leading:16pt,spacing:8pt);[教育部116年留學獎學金甄試];linebreak();[研究計畫（或實務報告）]})
  h([壹、研究計畫（或實務報告）名稱（題目）：])
  if has(get("title")){get("title")}
  h([貳、研究計畫（或實務報告）摘要：])
  if has(s("abstract")){[中文摘要];s("abstract")}
  if has(s("abstract-en")){[英文摘要];text(font:latin-serif,lang:"en",s("abstract-en"))}
  h([參、研究計畫（或實務報告）內容：])
  s("body")
  h([肆、預期完成之工作及具體成果：])
  s("expected-results")
  if has(s("bib_manual")) or has(s("bibliography")) or slots.at("bib_entries",default:()).len() > 0{h([參考文獻]);bib()}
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
  if has(s("appendix")){render-appendix(s("appendix"), bare:{h([附錄])})}
}
